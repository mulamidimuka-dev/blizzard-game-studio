import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.blizzardgamestudio.ultraplanetexplorer',
  appName: 'Ultra Planet Explorer',
  webDir: 'dist',
  bundledWebRuntime: false,
  android: {
    backgroundColor: '#101b24',
    allowMixedContent: false,
  },
};

export default config;
