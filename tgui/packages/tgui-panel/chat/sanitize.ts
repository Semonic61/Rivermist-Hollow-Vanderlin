/**
 * Sanitizes chat HTML before the renderer turns it into DOM nodes.
 *
 * The panel is served by DreamSeeker's local HTTP server, which treats
 * any request with a query (`?src=...`, `winset?command=...`) as a Topic
 * or client command. A tag or style that loads such a URL fires it as
 * soon as the message renders, without a click, so on top of the usual
 * script filtering these URLs are removed from every attribute that
 * fetches. Links keep only Topic, web and a few known command targets.
 */

import DOMPurify from 'dompurify';

// Own instance, so these hooks don't reach tgui's shared DOMPurify.
const purifier = DOMPurify();

/** Chat never needs page styles, frames, media players or form controls. */
const FORBID_TAGS = [
  'audio',
  'button',
  'form',
  'iframe',
  'input',
  'link',
  'option',
  'select',
  'source',
  'style',
  'textarea',
  'track',
  'video',
];

/** Attributes that make the browser request a URL on render. */
const FETCH_ATTRS = [
  'action',
  'background',
  'data',
  'formaction',
  'poster',
  'src',
];

const BYOND_SCHEME = /^byond:/i;
const TOPIC_LINK = /^(?:byond:\/\/)?\?\S*$/i;
const COMMAND_LINK = /^byond:\/\/winset\?command=([^&;\s]*)$/i;
/** The only client commands DM links to from chat. A link to any other command runs it on click. */
const SAFE_COMMANDS = new Set(['.reconnect', 'mentorhelp', 'wiki']);
const REMOTE_URL = /^https?:\/\//i;
const LOOPBACK_URL =
  /^https?:\/\/(?:localhost|127(?:\.\d{1,3}){3}|\[::1\])(?:[:/?#]|$)/i;
const DATA_IMAGE = /^data:image\//i;
const ANY_SCHEME = /^[a-z][a-z\d+.-]*:/i;
const CSS_FETCH = /(?:url|image-set|image|cross-fade|element)\s*\(/i;

/** TRUE if loading this URL could reach DreamSeeker as a Topic or command. */
export function isTopicUrl(value: string): boolean {
  const url = value.trim();
  if (REMOTE_URL.test(url)) {
    return LOOPBACK_URL.test(url);
  }
  if (DATA_IMAGE.test(url)) {
    return false;
  }
  return (
    ANY_SCHEME.test(url) ||
    url.startsWith('//') ||
    url.includes('?') ||
    /%3f/i.test(url)
  );
}

/**
 * TRUE for links chat may keep: Topic links, web pages, anchors and the few
 * command links DM sends. `winset?command=` with any other command would
 * run that verb, SDQL included, as whoever clicks it.
 */
export function isSafeLink(value: string): boolean {
  const href = value.trim();
  if (TOPIC_LINK.test(href) || REMOTE_URL.test(href) || href.startsWith('#')) {
    return true;
  }
  const command = COMMAND_LINK.exec(href);
  if (!command) {
    return false;
  }
  try {
    return SAFE_COMMANDS.has(decodeURIComponent(command[1]).toLowerCase());
  } catch {
    return false;
  }
}

if (purifier.isSupported) {
  // DOMPurify drops unknown schemes; DM links use byond:// and need a click.
  purifier.addHook('uponSanitizeAttribute', (_node, data) => {
    if (
      data.attrName === 'href' &&
      BYOND_SCHEME.test(data.attrValue.trim()) &&
      isSafeLink(data.attrValue)
    ) {
      data.forceKeepAttr = true;
    }
  });

  purifier.addHook('afterSanitizeAttributes', (node) => {
    if (!(node instanceof Element)) {
      return;
    }
    const href = node.getAttribute('href');
    if (href !== null && !isSafeLink(href)) {
      node.removeAttribute('href');
    }
    node.removeAttribute('srcset');
    for (const attr of FETCH_ATTRS) {
      const value = node.getAttribute(attr);
      if (value !== null && isTopicUrl(value)) {
        node.removeAttribute(attr);
      }
    }
    const style = (node as HTMLElement).style;
    if (!style?.length) {
      return;
    }
    // The CSS parser resolves escapes, so url() can't hide from this check.
    // Custom properties keep raw text and are dropped outright.
    for (const property of Array.from(style)) {
      if (
        property.startsWith('--') ||
        CSS_FETCH.test(style.getPropertyValue(property))
      ) {
        style.removeProperty(property);
      }
    }
    if (!style.length) {
      node.removeAttribute('style');
    }
  });
}

/**
 * Returns safe HTML for a chat message.
 *
 * @param links - FALSE removes links too, for history restored from storage.
 */
export function sanitizeChatHtml(html: string, links = true): string {
  // Unsupported DOMPurify returns its input untouched.
  if (!purifier.isSupported) {
    const text = document.createElement('span');
    text.textContent = html;
    return text.innerHTML;
  }
  return purifier.sanitize(html, {
    USE_PROFILES: { html: true },
    FORBID_TAGS: links ? FORBID_TAGS : [...FORBID_TAGS, 'a'],
  });
}

/**
 * Sanitizes the HTML payload of a chat message in place.
 * Without DOMPurify support the markup is shown as plain text.
 */
export function sanitizeChatMessage<
  T extends { html?: unknown; text?: unknown },
>(message: T, links = true): T {
  const html = message?.html;
  if (typeof html !== 'string') {
    return message;
  }
  if (!purifier.isSupported) {
    message.text ||= html;
    delete message.html;
    return message;
  }
  message.html = sanitizeChatHtml(html, links);
  return message;
}
