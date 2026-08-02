export default {
  async fetch(request, env) {
    if (env.ASSETS && typeof env.ASSETS.fetch === 'function') {
      return env.ASSETS.fetch(request);
    }

    return new Response('Nort Finance temporariamente indisponível.', {
      status: 503,
      headers: { 'content-type': 'text/plain; charset=UTF-8' }
    });
  }
};
