{{flutter_js}}
{{flutter_build_config}}

async function start() {
  const isDebug = _flutter.buildConfig.builds.some(
    (build) => build.compileTarget === 'dartdevc',
  );
  if (!isDebug && 'serviceWorker' in navigator) {
    try {
      await navigator.serviceWorker.register('puppet_offline.js');
      if (!navigator.serviceWorker.controller) {
        await new Promise((resolve) => {
          const ready = () => {
            clearTimeout(timeout);
            navigator.serviceWorker.removeEventListener('controllerchange', ready);
            resolve();
          };
          const timeout = setTimeout(ready, 3000);
          navigator.serviceWorker.addEventListener('controllerchange', ready);
        });
      }
    } catch (error) {
      console.warn('Offline startup is unavailable', error);
    }
  }
  _flutter.loader.load();
}

start();
