import { DmIcon } from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type BottleStyle = {
  id: string;
  name: string;
  icon_state: string;
};

type BottleKitData = {
  styles: BottleStyle[];
  selected: string;
  icon: string;
  language: string;
};

export const BottleKit = () => {
  const { act, data } = useBackend<BottleKitData>();
  const russian = data.language === 'ru';

  return (
    <Window width={650} height={580} theme="vanderlin">
      <Window.Content scrollable>
        <div className="BottleKit">
          <h2>{russian ? 'Набор для розлива' : 'Bottlin’ kit'}</h2>
          <p>
            {russian
              ? 'Выберите бутылку для следующего розлива.'
              : 'Choose the bottle for your next batch.'}
          </p>
          <div className="BottleKit__grid">
            {data.styles.map((style) => (
              <button
                type="button"
                key={style.id}
                className={`BottleKit__choice ${data.selected === style.id ? 'selected' : ''}`}
                aria-pressed={data.selected === style.id}
                onClick={() => act('select', { style: style.id })}
              >
                <span className="BottleKit__sprite">
                  <DmIcon
                    icon={data.icon}
                    icon_state={style.icon_state}
                    width="64px"
                    height="64px"
                  />
                  <DmIcon
                    icon={data.icon}
                    icon_state={`${style.icon_state}cork`}
                    width="64px"
                    height="64px"
                  />
                </span>
                <span>{style.name}</span>
              </button>
            ))}
          </div>
        </div>
      </Window.Content>
    </Window>
  );
};
