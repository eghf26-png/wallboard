// Room door-sign configuration.
// Same Microsoft app registration as the other boards (browser PKCE, not a secret).
// Each frame opens this page with ?room=<key>, e.g. .../rooms/?room=conference
window.ROOM_CONFIG = {
  clientId: "64d895e8-19e5-4ce3-9310-bf53ff78793f",
  tenantId: "765842c8-2727-46b3-a91b-4e67225d83f0",
  timezone: "GMT Standard Time",

  // false = show only Free / In use with times (uses free/busy, no extra permissions).
  // true  = also show the meeting subject (needs the signed-in account to have
  //         reviewer access to each room calendar).
  showSubjects: false,

  // Fill in each room's booking email address (its 365 room mailbox).
  rooms: {
    conference: { name: "Conference Room", building: "Control Tower",      upn: "" },
    spitfire:   { name: "Spitfire Lounge",  building: "Control Tower",      upn: "" },
    pilots:     { name: "Pilots Lounge",    building: "Control Tower",      upn: "" },
    mr1:        { name: "Meeting Room 1",   building: "Facilities Building", upn: "" },
    mr2:        { name: "Meeting Room 2",   building: "Facilities Building", upn: "" }
  }
};
