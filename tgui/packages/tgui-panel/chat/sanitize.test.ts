import { describe, expect, it } from 'bun:test';

import {
  isSafeLink,
  isTopicUrl,
  sanitizeChatHtml,
  sanitizeChatMessage,
} from './sanitize';

// happy-dom can't run DOMPurify: it keeps <script> and drops <b>.
// These cases are checked in a real browser instead.
const domPurifyWorks =
  sanitizeChatHtml('<b>x</b><script></script>') === '<b>x</b>';

function parse(html: string): DocumentFragment {
  const template = document.createElement('template');
  template.innerHTML = html;
  return template.content;
}

describe.skipIf(!domPurifyWorks)('sanitizeChatHtml', () => {
  it('removes scripts and event handlers', () => {
    const html = sanitizeChatHtml(
      '<span>hi</span><script>alert(1)</script><img src="x.png" onerror="alert(1)">',
    );
    const fragment = parse(html);
    expect(fragment.querySelector('script')).toBeNull();
    expect(fragment.querySelector('[onerror]')).toBeNull();
    expect(fragment.querySelector('img')?.getAttribute('src')).toBe('x.png');
  });

  it('keeps DM links, classes, styles and chat component data', () => {
    const html = sanitizeChatHtml(
      '<span class="notice" style="color: green">' +
        '<a href="?src=[0x1];observe=1">Observe</a>' +
        '<a href="byond://?src=[0x1];follow=1">Follow</a>' +
        '<span data-component="Tooltip" data-content="tip">x</span></span>',
    );
    const fragment = parse(html);
    const links = Array.from(fragment.querySelectorAll('a'), (link) =>
      link.getAttribute('href'),
    );
    expect(links).toEqual([
      '?src=[0x1];observe=1',
      'byond://?src=[0x1];follow=1',
    ]);
    expect(fragment.querySelector<HTMLElement>('.notice')?.style.color).toBe(
      'green',
    );
    expect(
      fragment.querySelector('[data-component]')?.getAttribute('data-content'),
    ).toBe('tip');
  });

  it('drops URLs that would reach DreamSeeker on render', () => {
    const html = sanitizeChatHtml(
      '<img id="a" src="?_src_=holder;admin_token=1;ban=1">' +
        '<img id="b" src="winset?command=.quit">' +
        '<img id="c" src="byond://?src=1">' +
        '<img id="d" src="http://127.0.0.1:1234/?src=1">' +
        '<img id="e" src="icon.png" srcset="?src=1 2x">' +
        '<table background="?src=1"><tr><td>t</td></tr></table>',
    );
    const fragment = parse(html);
    for (const id of ['a', 'b', 'c', 'd']) {
      expect(fragment.querySelector(`#${id}`)?.hasAttribute('src')).toBe(false);
    }
    expect(fragment.querySelector('#e')?.getAttribute('src')).toBe('icon.png');
    expect(fragment.querySelector('#e')?.hasAttribute('srcset')).toBe(false);
    expect(fragment.querySelector('table')?.hasAttribute('background')).toBe(
      false,
    );
  });

  it('strips CSS that loads URLs but keeps the rest of the style', () => {
    const html = sanitizeChatHtml(
      '<span id="a" style="color: red; background-image: url(\'?src=1\')">a</span>' +
        '<span id="b" style="--x: url(?src=1); font-weight: bold">b</span>' +
        '<span id="c" style="background: u\\72l(?src=1)">c</span>',
    );
    const fragment = parse(html);
    const a = fragment.querySelector<HTMLElement>('#a');
    expect(a?.style.color).toBe('red');
    expect(a?.getAttribute('style')).not.toContain('url');
    const b = fragment.querySelector<HTMLElement>('#b');
    expect(b?.style.fontWeight).toBe('bold');
    expect(b?.getAttribute('style')).not.toContain('--x');
    expect(
      fragment.querySelector('#c')?.getAttribute('style') ?? '',
    ).not.toMatch(/\(/);
  });

  it('removes forms, frames, media and page styles', () => {
    const html = sanitizeChatHtml(
      '<style>body{display:none}</style><iframe src="x"></iframe>' +
        '<form action="?src=1"><button>go</button><input></form>' +
        '<video src="x.mp4"></video><audio src="x.mp3"></audio><b>kept</b>',
    );
    const fragment = parse(html);
    expect(
      fragment.querySelector(
        'style, iframe, form, button, input, video, audio',
      ),
    ).toBeNull();
    expect(fragment.querySelector('b')?.textContent).toBe('kept');
  });

  it('drops links that run client commands', () => {
    const html = sanitizeChatHtml(
      '<a id="a" href="byond://winset?command=SDQL2-query%20CALL%20gib()">(JMP)</a>' +
        '<a id="b" href="winset?command=Say%20hi">x</a>' +
        '<a id="c" href="byond://winset?command=.reconnect">reconnect</a>' +
        '<map><area id="d" href="winset?command=.quit"></map>',
    );
    const fragment = parse(html);
    expect(fragment.querySelector('#a')?.hasAttribute('href')).toBe(false);
    expect(fragment.querySelector('#b')?.hasAttribute('href')).toBe(false);
    expect(fragment.querySelector('#c')?.getAttribute('href')).toBe(
      'byond://winset?command=.reconnect',
    );
    expect(fragment.querySelector('#d')?.hasAttribute('href') ?? false).toBe(
      false,
    );
  });

  it('removes links from restored history', () => {
    const html = sanitizeChatHtml('<a href="?src=1">old</a>', false);
    expect(parse(html).querySelector('a')).toBeNull();
  });
});

describe('isTopicUrl', () => {
  it('allows assets, remote images and data images', () => {
    expect(isTopicUrl('asset.abc123.png')).toBe(false);
    expect(isTopicUrl('https://files.catbox.moe/a.png?v=1')).toBe(false);
    expect(isTopicUrl('data:image/png;base64,AAAA')).toBe(false);
  });

  it('flags topic, command and loopback URLs', () => {
    expect(isTopicUrl('?src=1')).toBe(true);
    expect(isTopicUrl(' winset?command=.quit')).toBe(true);
    expect(isTopicUrl('x%3Fsrc=1')).toBe(true);
    expect(isTopicUrl('byond://?src=1')).toBe(true);
    expect(isTopicUrl('//127.0.0.1:5000/?src=1')).toBe(true);
    expect(isTopicUrl('http://localhost:5000/x.png')).toBe(true);
    expect(isTopicUrl('javascript:alert(1)')).toBe(true);
  });
});

describe('isSafeLink', () => {
  it('keeps Topic, web and known command links', () => {
    expect(isSafeLink('?src=[0x1];observe=1')).toBe(true);
    expect(isSafeLink('byond://?_src_=holder;ahelp=1')).toBe(true);
    expect(isSafeLink('https://example.com/wiki')).toBe(true);
    expect(isSafeLink('#top')).toBe(true);
    expect(isSafeLink('byond://winset?command=mentorhelp')).toBe(true);
    expect(isSafeLink('byond://winset?command=wiki')).toBe(true);
  });

  it('refuses other commands and winset forms', () => {
    expect(
      isSafeLink('byond://winset?command=SDQL2-query%20CALL%20gib()'),
    ).toBe(false);
    expect(isSafeLink('byond://winset?command=.reconnect%20x')).toBe(false);
    expect(isSafeLink('byond://winset?command=wiki;command=.quit')).toBe(false);
    expect(isSafeLink('byond://winset?id=mainwindow&is-visible=false')).toBe(
      false,
    );
    expect(isSafeLink('winset?command=Say%20hi')).toBe(false);
    expect(isSafeLink('byond://winget?id=x')).toBe(false);
    expect(isSafeLink('javascript:alert(1)')).toBe(false);
  });
});

describe('sanitizeChatMessage', () => {
  it('leaves plain text messages alone', () => {
    const message = { text: '<b>not html</b>' };
    expect(sanitizeChatMessage(message)).toEqual({ text: '<b>not html</b>' });
  });

  it.skipIf(!domPurifyWorks)('sanitizes the html payload in place', () => {
    const message = { html: '<img src=x onerror=alert(1)>' };
    sanitizeChatMessage(message);
    expect(message.html).not.toContain('onerror');
  });

  it('ignores missing payloads', () => {
    expect(sanitizeChatMessage(null as never)).toBeNull();
  });
});
