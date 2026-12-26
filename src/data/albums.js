// Album Configuration
// Add new albums here - this is the single source of truth for all photo albums

export const albums = [
  {
    slug: 'marfa',
    name: 'Marfa',
    thumbnailPhoto: 10,
    albumDescription: '',
    photos: [
      { caption: 'Marfa, 2025' },
      { caption: 'Marfa, 2025' },
      { caption: 'Marfa, 2025' },
      { caption: 'Marfa, 2025' },
      { caption: 'Marfa, 2025' },
      { caption: 'Marfa, 2025' },
      { caption: 'Marfa, 2025' },
      { caption: 'Marfa, 2025' },
      { caption: 'Marfa, 2025' },
      { caption: 'Border Patrol Blimp, Marfa, 2025' }
    ]
  },
  {
    slug: 'rabat',
    name: 'Rabat',
    thumbnailPhoto: 5, // Specify which photo number to use as thumbnail (default: 1)
    albumDescription: 'These photographs will accompany an upcoming book about the history of women\'s health in Morocco. All were taken at l\'Hôpital de Maternité et Santé Reproductrice les Orangers.',
    photos: [
      { caption: 'Rabat, Morocco, 2024' },
      { caption: 'Rabat, Morocco, 2024' },
      { caption: 'Rabat, Morocco, 2024' },
      { caption: 'Rabat, Morocco, 2024' },
      { caption: 'Rabat, Morocco, 2024' },
      { caption: 'Rabat, Morocco, 2024' },
      { caption: 'Rabat, Morocco, 2024' },
      { caption: 'Rabat, Morocco, 2024' },
      { caption: 'Rabat, Morocco, 2024' },
      { caption: 'Rabat, Morocco, 2024' },
      { caption: 'Rabat, Morocco, 2024' }
    ]
  },
  {
    slug: 'tamarac',
    name: 'Tamarac',
    thumbnailPhoto: 2,
    albumDescription: '',
    photos: [
      { caption: 'Breakfast with dad and grandpa Billy, Tamarac, Florida, 2021' },
      { caption: 'Tamarac, Florida, 2021' },
      { caption: 'Tamarac, Florida, 2021' },
      { caption: 'Tamarac, Florida, 2021' }
    ]
  },
  {
    slug: 'camogli',
    name: 'Camogli',
    thumbnailPhoto: 6,
    albumDescription: '',
    photos: [
      { caption: 'Camogli, Italy, 2019' },
      { caption: 'Camogli, Italy, 2019' },
      { caption: 'Camogli, Italy, 2019' },
      { caption: 'Camogli, Italy, 2019' },
      { caption: 'Camogli, Italy, 2019' },
      { caption: 'Camogli, Italy, 2019' },
      { caption: 'Daniel and Charlotte and their jellyfish stings, Camogli, Italy, 2019' },
      { caption: 'Camogli, Italy, 2019' },
      { caption: 'Camogli, Italy, 2019' }
    ]
  },
  {
    slug: 'iowa',
    name: 'Iowa',
    thumbnailPhoto: 1,
    albumDescription: '',
    photos: [
      { caption: 'American Legion Park, West Des Moines, Iowa, 2019' },
      { caption: 'Madison County Fair, Winterset, Iowa, 2019' },
      { caption: 'Madison County Fair, Winterset, Iowa, 2019' },
      { caption: 'Snookies Malt Shop, Des Moines, Iowa, 2019' },
      { caption: 'Snookies Malt Shop, Des Moines, Iowa, 2019' },
      { caption: 'Iowa State Fair, Des Moines, Iowa, 2019' },
      { caption: 'Iowa State Fair, Des Moines, Iowa, 2019' },
      { caption: 'Iowa State Fair, Des Moines, Iowa, 2019' },
      { caption: 'Iowa State Fair, Des Moines, Iowa, 2019' },
      { caption: 'Iowa State Fair, Des Moines, Iowa, 2019' },
      { caption: 'Iowa State Fair, Des Moines, Iowa, 2019' }
    ]
  },
  {
    slug: 'party',
    name: 'Party',
    thumbnailPhoto: 1,
    albumDescription: '',
    photos: [
      { caption: 'Halloween, Queens, 2021' },
      { caption: 'Halloween, Bushwick, 2022' },
      { caption: 'Scotty\'s Birthday, Brooklyn, 2022' },
      { caption: 'Scotty\'s Birthday, Brooklyn, 2022' },
      { caption: 'Chiara\'s Birthday, France, 2024' },
      { caption: 'Chiara\'s Birthday, France, 2024' },
      { caption: 'Chiara\'s Birthday, France, 2024' }
    ]
  },
  {
    slug: 'phone',
    name: 'Phone',
    thumbnailPhoto: 'evanston-sunset-2013',
    albumDescription: '',
    format: 'jpg', // HDR JPEGs made with scripts/heic_to_hdr_jpg.swift (WebP would drop the HDR)
    cameraRoll: true, // Opens as a grid of thumbnails (thumbs/<file>.jpg); tapping one opens the viewer
    // Oldest first. `file` is the photo's name on Backblaze, without .jpg: place-subject-year
    photos: [
      { file: 'evanston-sunset-2013', caption: 'Evanston, Illinois, 2013' },
      { file: 'central-park-ducks-2022', caption: 'Central Park, New York, 2022' },
      { file: 'bushwick-picnic-2022', caption: 'Bushwick, New York, 2022' },
      { file: 'paris-dog-2023', caption: 'Paris, France, 2023' },
      { file: 'chicago-bathtub-2023', caption: 'Chicago, Illinois, 2023' },
      { file: 'silver-lake-chain-2023', caption: 'Silver Lake, Los Angeles, 2023' },
      { file: 'fulton-street-cameras-2023', caption: 'Fulton Street, New York, 2023' },
      { file: 'harlem-lanterns-2023', caption: 'Harlem, New York, 2023' },
      { file: 'mexico-city-van-2023', caption: 'Near Mexico City, Mexico, 2023' },
      { file: '110th-street-stairs-2024', caption: '110th Street, New York, 2024' },
      { file: 'park-slope-fish-2024', caption: 'Park Slope, New York, 2024' },
      { file: 'park-slope-rain-2024', caption: 'Park Slope, New York, 2024' },
      { file: 'rawdon-snow-2025', caption: 'Rawdon, Quebec, 2025' },
      { file: 'alpine-sunset-2025', caption: 'Near Alpine, Texas, 2025' },
      { file: 'norridge-umbrellas-2025', caption: 'Norridge, Illinois, 2025' },
      { file: 'baltimore-room-2025', caption: 'Baltimore, Maryland, 2025' },
      { file: 'provincetown-lobster-2026', caption: 'Provincetown, Massachusetts, 2026' },
      { file: 'cape-cod-marsh-2026', caption: 'Cape Cod, Massachusetts, 2026' },
      { file: 'coxsackie-drive-in-2026', caption: 'Coxsackie, New York, 2026' }
    ]
  },
  // Add more albums here following the same structure:
  // {
  //   slug: 'album-folder-name',           // Must match Backblaze folder name
  //   name: 'Display Name',               // Shown on the albums page
  //   thumbnailPhoto: 1,                  // Which photo number to use as thumbnail (default: 1)
  //   albumDescription: 'Longer text about the album project', // Optional, shown below photos
  //   photos: [
  //     { caption: 'Photo 1 caption' },   // Optional captions for each photo
  //     { caption: 'Photo 2 caption' },   // Photos are numbered 1.jpg, 2.jpg, etc.
  //     { caption: '' },                  // Empty string for no caption
  //     // ... add one entry per photo
  //   ]
  // }
];

// Helper function to get album data
export function getAlbum(slug) {
  return albums.find(album => album.slug === slug);
}

// Helper function to get album count
export function getAlbumPhotoCount(slug) {
  const album = getAlbum(slug);
  return album ? album.photos.length : 0;
}