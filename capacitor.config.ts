import type { CapacitorConfig } from '@capacitor/cli'
import appConfig from './app.config.json'

const config: CapacitorConfig = {
  appId: appConfig.appId,
  appName: appConfig.appName,
  webDir: 'dist',
  plugins: {
    SplashScreen: {
      launchShowDuration: 1200,
      launchAutoHide: true,
      backgroundColor: '#F5F0E6',
      showSpinner: false,
    },
    PushNotifications: {
      // Affiche aussi la notification quand l'app est au premier plan.
      presentationOptions: ['badge', 'sound', 'alert'],
    },
    StatusBar: {
      style: 'LIGHT',
      backgroundColor: '#F5F0E6',
    },
  },
}

export default config
