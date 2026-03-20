from PIL import Image, ImageDraw, ImageFont

def make_img(color, text, filename):
    img = Image.new('RGB', (256, 256), color=color)
    d = ImageDraw.Draw(img)
    d.text((50, 110), text, fill=(255, 255, 255))
    img.save(filename)

make_img((20, 50, 150), "Jaina", "assets/jaina.png")
make_img((150, 30, 30), "Garrosh", "assets/garrosh.png")
