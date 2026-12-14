import os
from rembg import remove, new_session
from PIL import Image

ATT = "/mnt/user-data/attachments/23ffa908-476d-5388-ae3a-f4f50191002e"
jobs = {
    "face":   "cdc931bb-image.jpg",  # IMG_5032 stair portrait, front-facing
    "chin":   "e20a543b-image.jpg",  # IMG_5688 chin resting
    "peek":   "4ad81139-image.jpg",  # IMG_4878 peeking over cushion
}
sess = new_session("u2net")
for name, fn in jobs.items():
    src = os.path.join(ATT, fn)
    img = Image.open(src).convert("RGBA")
    out = remove(img, session=sess, post_process_mask=True)
    # trim to the cat's bounding box
    bbox = out.getbbox()
    if bbox:
        out = out.crop(bbox)
    out.save(f"/home/claude/wallboard/cat-work/{name}.png")
    print(name, "->", out.size)
print("done")
