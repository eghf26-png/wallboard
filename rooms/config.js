// Room door-sign configuration. No secrets here: the feed address and key
// come in the Fully start URL (?room=conference&feed=...&k=...) and are kept on the frame.
window.ROOM_CONFIG = {
  rooms: {
    conference: { name: "Conference Room", building: "Control Tower" },
    spitfire:   { name: "Spitfire Lounge",  building: "Control Tower" },
    pilots:     { name: "Pilots Lounge",    building: "Control Tower" },
    mr1:        { name: "Meeting Room 1",   building: "Facilities Building" },
    mr2:        { name: "Meeting Room 2",   building: "Facilities Building" }
  }
};
