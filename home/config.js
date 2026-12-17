// Home Board configuration (W James livery).
// Microsoft IDs are the same app registration as the office board — not secrets
// (browser PKCE sign-in). The home board only READS the calendar; new
// appointments are created server-side via the Make webhook below.
window.HOME_CONFIG = {
  clientId: "64d895e8-19e5-4ce3-9310-bf53ff78793f",
  tenantId: "765842c8-2727-46b3-a91b-4e67225d83f0",
  timezone: "GMT Standard Time",

  // Origin for the road times. Deliberately the Tozer Way / St Pancras junction
  // in Chichester, not the house — the repo is public.
  home: { name: "Home", lat: 50.8374, lon: -0.7712 },

  // Weather panels, left to right.
  weather: [
    { name: "Chichester",     lat: 50.8363, lon: -0.7792 },
    { name: "Lee-on-Solent",  lat: 50.8139, lon: -1.1863 },
    { name: "Old Buckenham",  lat: 52.5074, lon:  1.0375 }
  ],

  // Road times from home to each of these, from Google through Make.
  // g is the place's number in the Make scenario, which holds the addresses.
  // greenMax / amberMax are drive-time thresholds in minutes: at or under
  // greenMax shows green, up to amberMax shows amber, beyond shows red.
  travel: [
    { name: "Solent Airport",  lat: 50.8139, lon: -1.1863, greenMax: 35,  amberMax: 50, g:0 },
    { name: "Old Buckenham",   lat: 52.5074, lon:  1.0375, greenMax: 235, amberMax: 265, g:2 },
    { name: "Goodwood Hotel",  lat: 50.8746, lon: -0.7460, greenMax: 12,  amberMax: 20, g:1 }
  ],

  // Diary feed is NOT held here (this page is public). The frame passes the feed
  // URL and its secret key as ?feed=...&k=... in Fully's start URL, so the diary
  // only loads on the frame itself. Left blank on purpose.
  feedUrl: "",

  // Make.com webhook that takes an audio note and creates the Outlook event.
  // Left blank until the Make scenario is built; the button stays dormant until then.
  webhookUrl: ""
};
