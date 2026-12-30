"""Road times in live traffic for the home and bedside boards.

Runs on GitHub Actions (free), so the boards need no Make credits for traffic.
Started a little early, because GitHub can start a job late; it then waits for
07:00, 07:30, 08:00 or 18:00 UK time. Writes travel.json: t is the time in ms, d holds
seconds (s) and metres (m) by place: 0 Solent Airport, 1 Goodwood, 2 Old Buckenham.
The key is the repository secret GOOGLE_MAPS_KEY. It is never printed or saved.
"""
import datetime as dt, json, os, subprocess, sys, time, urllib.error, urllib.request
from zoneinfo import ZoneInfo

SLOTS = [(7, 0), (7, 30), (8, 0), (18, 0)]
EARLY, LATE = 65 * 60, 5 * 3600         # seconds: how far ahead to wait, how late still counts (GitHub can start a scheduled job hours late)
PLACES = ["Solent Airport, Daedalus Drive, Lee-on-the-Solent PO13 9FZ, UK",
          "The Goodwood Hotel, Chichester PO18 0QB, UK",
          "Old Buckenham Aerodrome, Norfolk NR17 1PU, UK"]
ORIGIN = {"latitude": 50.8374, "longitude": -0.7712}   # Tozer Way / St Pancras junction, not the house


def slots_ahead(now, last_ms):
    """The slots this run should fill, as epoch seconds."""
    day = dt.datetime.fromtimestamp(now, ZoneInfo("Europe/London"))
    times = [day.replace(hour=h, minute=m, second=0, microsecond=0).timestamp() for h, m in SLOTS]
    return [t for t in times if t - EARLY <= now <= t + LATE and last_ms < t * 1000]


def fetch(key):
    body = {"origins": [{"waypoint": {"location": {"latLng": ORIGIN}}}],
            "destinations": [{"waypoint": {"address": p}} for p in PLACES],
            "travelMode": "DRIVE", "routingPreference": "TRAFFIC_AWARE"}
    req = urllib.request.Request(
        "https://routes.googleapis.com/distanceMatrix/v2:computeRouteMatrix", json.dumps(body).encode(),
        {"Content-Type": "application/json", "X-Goog-Api-Key": key,
         "X-Goog-FieldMask": "destinationIndex,duration,distanceMeters,condition"})
    try:
        with urllib.request.urlopen(req, timeout=20) as r:
            rows = json.load(r)
    except urllib.error.HTTPError as e:
        raise RuntimeError("Google answered HTTP %d" % e.code) from None   # the body can hold project details: the log is public
    d = {str(e.get("destinationIndex", 0)): {"s": float(e["duration"].rstrip("s")), "m": e.get("distanceMeters", 0)}
         for e in rows if e.get("duration")}
    if not d:
        raise RuntimeError("Google sent no times")
    return d


def save(d, path="travel.json"):
    with open(path, "w") as f:
        json.dump({"t": int(time.time() * 1000), "d": d}, f)


def push():
    for c in (["add", "travel.json"], ["commit", "-qm", "Road times"], ["push", "-q", "origin", "HEAD:travel"]):
        subprocess.run(["git", *c], check=True)


def main():
    key = os.environ.get("GOOGLE_MAPS_KEY", "").strip()
    if not key:
        print("No GOOGLE_MAPS_KEY secret.")
        return
    try:
        last = json.load(open("travel.json"))["t"]
    except (OSError, ValueError, KeyError):
        last = 0
    if os.environ.get("NOW") == "1":    # started by hand
        save(fetch(key)); push(); print("Saved"); return
    todo = slots_ahead(time.time(), last)
    if not todo:
        print("Nothing due.")
    failed = False
    for t in todo:
        if last >= t * 1000:            # an earlier fetch in this run already covers this slot (a late start)
            continue
        time.sleep(max(0, t + 2 - time.time()))
        for attempt in range(3):
            try:
                save(fetch(key)); push(); last = int(time.time() * 1000); print("Saved"); break
            except (RuntimeError, OSError, ValueError, subprocess.SubprocessError) as e:   # the key is in no message
                print("Try %d: %s" % (attempt + 1, e)); time.sleep(60)
        else:
            failed = True
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
