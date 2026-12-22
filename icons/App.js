import { useEffect, useState } from 'react';
import { Text } from 'react-native';
import { requireNativeModule } from 'expo-modules-core';
const m = requireNativeModule('IconTest');
export default function App() {
  const [t, setT] = useState('');
  useEffect(() => {
    (async () => {
      const out = [];
      const step = async (l, f) => { try { out.push(`${l}=${await f()}`); } catch (e) { out.push(`${l}=ERR ${e.message}`); } };
      await new Promise((r) => setTimeout(r, 1500));
      await step('start', () => m.getIcon());
      for (const n of ['Light', 'Pink', 'Midnight', 'Grey', 'Grey', 'Nope', null]) {
        await step(`set ${n}`, () => m.setIcon(n));
        await step('now', () => m.getIcon());
      }
      console.error('ICONRESULT ' + out.join('; '));
      setT(out.join('\n'));
    })();
  }, []);
  return <Text style={{ marginTop: 100 }}>{t}</Text>;
}
