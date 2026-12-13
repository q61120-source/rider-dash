import { defineConfig } from '@apps-in-toss/web-framework/config';

export default defineConfig({
  appName: 'rider-dash',
  permissions: [],
  webView: {
    allowsInlineMediaPlayback: true,
    bounces: false,
    pullToRefreshEnabled: false,
    overScrollMode: 'never',
    mediaPlaybackRequiresUserAction: false,
    allowsBackForwardNavigationGestures: false,
  },
  webBundleDir: 'dist',
});
