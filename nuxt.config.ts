export default defineNuxtConfig({
  compatibilityDate: '2026-11-01',
  devtools: { enabled: false },
  // Keep unctx resolution consistent across the Vite SSR module graph.
  vite: { ssr: { noExternal: ['unctx'] } },
  css: ['~/assets/css/main.css'],
  app: {
    head: {
      htmlAttrs: { lang: 'pt-BR' },
      title: 'Mercadinho OS',
      meta: [
        { name: 'description', content: 'Gestão simples e confiável para mercadinhos.' },
      ],
    },
  },
})
