import { useState } from 'react';
import { Button, Input, Stack, TextArea } from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type LabelData = {
  name: string;
  description: string;
  max_name: number;
  max_description: number;
  language: string;
};

export const BottleLabel = () => {
  const { act, data } = useBackend<LabelData>();
  const [name, setName] = useState(data.name);
  const [description, setDescription] = useState(data.description);
  const russian = data.language === 'ru';
  const valid =
    !!name.trim() &&
    Array.from(name.trim()).length <= data.max_name &&
    Array.from(description.trim()).length <= data.max_description;

  return (
    <Window width={440} height={370} theme="vanderlin">
      <Window.Content>
        <Stack vertical fill>
          <Stack.Item>{russian ? 'Название предмета' : 'Item name'}</Stack.Item>
          <Stack.Item>
            <Input
              fluid
              value={name}
              maxLength={data.max_name}
              onChange={setName}
            />
          </Stack.Item>
          <Stack.Item>
            {russian ? 'Описание предмета' : 'Item description'}
          </Stack.Item>
          <Stack.Item grow>
            <TextArea
              fluid
              height="100%"
              value={description}
              maxLength={data.max_description}
              onChange={setDescription}
            />
          </Stack.Item>
          <Stack.Item>
            <Button
              fluid
              icon="pen"
              disabled={!valid}
              onClick={() => act('save', { name, description })}
            >
              {russian ? 'Записать этикетку' : 'Write label'}
            </Button>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
