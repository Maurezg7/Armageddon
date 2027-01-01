"""Compare the frontal concept and the rendered blockout mask at equal height."""
import argparse
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


parser = argparse.ArgumentParser()
parser.add_argument("--reference", required=True, type=Path)
parser.add_argument("--mask", required=True, type=Path)
parser.add_argument("--out", required=True, type=Path)
parser.add_argument("--rear-reference", type=Path)
parser.add_argument("--views", type=Path)
opts = parser.parse_args()
reference = Image.open(opts.reference).convert("RGB")
if reference.size != (864, 1152):
    parser.error("expected the 864 × 1152 frontal reference used for the stage 1 measurements")
reference = reference.crop((0, 79, 864, 1093))
alpha = Image.open(opts.mask).convert("RGBA").getchannel("A")
alpha = alpha.point(lambda value: 255 if value >= 128 else 0)
bounds = alpha.getbbox()
if not bounds:
    parser.error("mask has no opaque pixels")
alpha = alpha.crop(bounds)
silhouette = Image.new("RGB", alpha.size, "white")
silhouette.paste("black", (0, 0, *alpha.size), alpha)

height = 610
board = Image.new("RGB", (1120, 704), "white")
draw = ImageDraw.Draw(board)
font = ImageFont.truetype("DejaVuSans.ttf", 20)
for panel, label, center in ((reference, "Referencia frontal", 280),
                             (silhouette, "Silueta del blockout", 840)):
    width = round(panel.width*height/panel.height)
    panel = panel.resize((width,height), Image.Resampling.LANCZOS)
    board.paste(panel, (center-width//2, 58))
    draw.text((center,32),label,fill="#333",font=font,anchor="mm")
draw.line((560,45,560,678),fill="#dedede")
board.save(opts.out)


if opts.rear_reference:
    if not opts.views:
        parser.error("--rear-reference requires --views")
    sheet = Image.open(opts.rear_reference).convert("RGB")
    if sheet.size != (1086, 1448):
        parser.error("expected the supplied 1086 × 1448 rear sheet")
    board = Image.new("RGB", (1120, 1260), "white")
    draw = ImageDraw.Draw(board)
    comparisons = [
        ("Perfil derecho de la lámina", sheet.crop((385,1153,475,1402)),
         "Perfil del blockout", opts.views/"side.png"),
        ("Espalda de la lámina", sheet.crop((0,16,744,1134)),
         "Espalda del blockout", opts.views/"back.png"),
    ]
    for row,(label,ref,model_label,file) in enumerate(comparisons):
        model = Image.open(file).convert("RGB").crop((0,63,700,638))
        for center,title,panel in ((280,label,ref),(840,model_label,model)):
            ratio = min(510/panel.width, 540/panel.height)
            panel = panel.resize((round(panel.width*ratio),round(panel.height*ratio)),
                                 Image.Resampling.LANCZOS)
            x,y = center-panel.width//2,row*630+51
            board.paste(panel,(x,y))
            draw.text((center,row*630+26),title,fill="#333",font=font,anchor="mm")
    board.save(opts.out.with_name("perfil_espalda_comparados.png"))
