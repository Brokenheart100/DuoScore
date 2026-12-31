"""Independent geometry reference. Run from the project root with PyMuPDF."""
from pathlib import Path
import pymupdf as pdf

root = Path("test/fixtures/p1")
root.mkdir(parents=True, exist_ok=True)
document = pdf.open()
for angle in [0, 90, 180, 270]:
    source = pdf.open()
    p = source.new_page(width=660, height=880)
    p.draw_rect((31, 41, 629, 839), color=(0, .35, .31), width=1)
    p.insert_text((92, 154), f"PAGE {angle//90+1}    /    {angle} deg", fontsize=34)
    p.insert_text((92, 189), "DuoScore    |    PAGE GEOMETRY", fontsize=18)
    p.draw_rect((92, 230, 150+angle, 245), fill=(.11, .45, .39))
    for x, y in [(54,64),(606,64),(606,816),(54,816),(330,440)]:
        p.draw_circle((x,y), 5, color=None, fill=(1,0,0))
    if angle == 270:
        page = document.new_page(width=660, height=880)
        page.insert_image(page.rect, pixmap=p.get_pixmap(matrix=pdf.Matrix(2,2)))
    else:
        document.insert_pdf(source)
        page = document[-1]
    page.set_cropbox((30, 40, 630, 840))
    page.set_rotation(angle)
document.save(root/"混合 旋转.pdf", garbage=4, deflate=True)
document.save(root/"加密.pdf", encryption=pdf.PDF_ENCRYPT_AES_256, owner_pw="owner", user_pw="reader", deflate=True)
(root/"损坏.pdf").write_bytes(b"%PDF-1.6\ntruncated")
