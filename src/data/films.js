// Film Configuration
// Add new films here - this is the single source of truth for all films

export const films = [
  // Add your films here
  {
    slug: 'months-at-home',
    name: 'Months at Home',
    type: 'mux',
    muxPlaybackId: 'ahWCfprrx76lwfld00olh5srfja00022Jf00VAOYbLGlhdQ',
    subtitle: '2021',
    description: 'My BA film thesis about my parents, filmed during the pandemic.'
  },
  {
    slug: '16mm-project',
    name: 'Lakeview / Hyde Park',
    type: 'moving-album',
    subtitle: '2020',
    videos: [
      { caption: 'a place to run, washington park' },
      { caption: 'view from behind my childhood house, lakeview' },
      { caption: 'where I would eat and study, hyde park' },
      { caption: 'view of middle school from the park, old town' },
      { caption: 'pickup basketball games played here, lakeview' },
      { caption: 'dad and david at home, lakeview' },
      { caption: 'view of my parents\' room from the hallway, lakeview' },
      { caption: 'the view outside my college bedroom, hyde park' },
      { caption: 'abi and mom at home, lakeview' }
    ],
    description: ''
  },
  {
    slug: 'to-make-matters-worse',
    name: 'To Make Matters Worse',
    type: 'mux',
    muxPlaybackId: 'Gvmd0001Edg0101gY8QS7jcbhWbw2uh01NZcX4BozHk7G6lE',
    aspectRatio: '3840 / 2024',
    subtitle: '2019',
    description: `A comedy centered on an otherwise perfect date that gets derailed by one of the date's friends who impersonates a waiter.`
  },
  {
    slug: 'open-circuit-short-circuit',
    name: 'Open Circuit Short Circuit Test',
    type: 'mux',
    muxPlaybackId: 'y2FtZTRkA0200YjjjHEtBHSiNJv9ovIaN8d016OE7IEx6M',
    aspectRatio: '2048 / 1080',
    title: '"open circuit and short circuit test 斷路以及短路測試"',
    subtitle: 'Liang-Jung Chen',
    description: `An exploration of the tangled digital connections that comprise everyday life. Performed as part of Playing House's inaugural installation series.

"Inspired by the artist's frustration in constantly searching for adapters while traveling in different countries, the live performance is based on an intricately woven structure consisting of cables, LEDs and other electronic components, a literal and metaphorical exploration of a 'circuit' in contemporary lives."

Film by Ethan MacCumber
September 2023 at Hudson Wilder`
  },
  // Example Mux film - uncomment and modify
  // {
  //   slug: 'film-name',             // Must match Backblaze folder name for thumbnail
  //   name: 'Film Display Name',     // Shown on the films page
  //   type: 'mux',                   // Either 'mux' or 'moving-album'
  //   muxPlaybackId: 'PLAYBACK_ID',  // From the Mux dashboard (public playback policy)
  //   aspectRatio: '16 / 9',         // Optional, defaults to 16 / 9
  //   title: 'Title Under The Film', // Optional, first line below the film; defaults to name
  //   subtitle: '2024',              // Optional, second line below the film
  //   description: 'Extended description about the film...' // Optional, below the title; the page scrolls to show it
  // },

  // Example moving album - uncomment and modify
  // {
  //   slug: 'moving-album',
  //   name: '16mm Project',
  //   type: 'moving-album',
  //   videos: [
  //     { caption: 'Scene 1' },
  //     { caption: 'Scene 2' },
  //     // ... one entry per video (1.mp4, 2.mp4, etc.)
  //   ],
  //   description: 'Shot on 16mm film...'
  // }
];

// Helper function to get thumbnail URL
export function getFilmThumbnail(slug) {
  return `https://f004.backblazeb2.com/file/ethan-site-media/videos/films/${slug}/cover_optimized.webm`;
}

// Helper function to get poster image URL
export function getFilmPoster(slug) {
  return `https://f004.backblazeb2.com/file/ethan-site-media/videos/films/${slug}/poster.png`;
}

// Helper function to get video base URL for moving albums
export function getMovingAlbumBaseUrl(slug) {
  return `https://f004.backblazeb2.com/file/ethan-site-media/videos/films/${slug}`;
}

// Helper function to get poster image URL for a specific video in a moving album
export function getMovingAlbumPoster(slug, index) {
  return `https://f004.backblazeb2.com/file/ethan-site-media/videos/films/${slug}/${index}_poster.webp`;
}

// Helper function to get a specific film
export function getFilm(slug) {
  return films.find(film => film.slug === slug);
}