const { withDangerousMod, withXcodeProject, IOSConfig } = require('expo/config-plugins');
const fs = require('fs');
const path = require('path');

const ICONS = require('./images/icons.json');
const IMAGES = 'images';
const TINTED = 'images/light.png';

const png = (name) => `${IMAGES}/${name.toLowerCase()}.png`;

function withIosIcons(config) {
  config = withDangerousMod(config, [
    'ios',
    (mod) => {
      const { projectRoot } = mod.modRequest;
      const assets = path.join(IOSConfig.Paths.getSourceRoot(projectRoot), 'Images.xcassets');
      const dark = [{ appearance: 'luminosity', value: 'dark' }];
      const tinted = [{ appearance: 'luminosity', value: 'tinted' }];
      const image = (filename, appearances) => ({
        filename,
        idiom: 'universal',
        platform: 'ios',
        size: '1024x1024',
        ...(appearances ? { appearances } : {}),
      });
      for (const { name } of ICONS) {
        const dir = path.join(assets, `${name}.appiconset`);
        fs.mkdirSync(dir, { recursive: true });
        fs.copyFileSync(path.join(projectRoot, png(name)), path.join(dir, 'icon.png'));
        fs.copyFileSync(path.join(projectRoot, TINTED), path.join(dir, 'tinted.png'));
        fs.writeFileSync(
          path.join(dir, 'Contents.json'),
          JSON.stringify(
            {
              images: [image('icon.png'), image('icon.png', dark), image('tinted.png', tinted)],
              info: { author: 'expo', version: 1 },
            },
            null,
            2,
          ),
        );
      }
      return mod;
    },
  ]);
  return withXcodeProject(config, (mod) => {
    const configs = mod.modResults.pbxXCBuildConfigurationSection();
    for (const entry of Object.values(configs)) {
      // The app's own configurations, not the project's or another target's.
      if (entry?.buildSettings?.ASSETCATALOG_COMPILER_APPICON_NAME) {
        entry.buildSettings.ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES = `"${ICONS.map((i) => i.name).join(' ')}"`;
      }
    }
    return mod;
  });
}

module.exports = (config) => withIosIcons(config);
