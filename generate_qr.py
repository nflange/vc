import qrcode

URL = "https://nflange.github.io/vc"  # No trailing slash

qr = qrcode.QRCode(
    version=None,
    error_correction=qrcode.constants.ERROR_CORRECT_M,
    border=0,  # Quiet zone is handled by the card layout
)
qr.add_data(URL)
qr.make(fit=True)

matrix = [[1 if cell else 0 for cell in row] for row in qr.get_matrix()]

with open("qr_matrix.scad", "w") as f:
    f.write(f"qr_size = {len(matrix)};\n")
    f.write("qr_matrix = [\n")
    for row in matrix:
        f.write(f"  {row},\n")
    f.write("];\n")

print(f"Wrote qr_matrix.scad ({len(matrix)}x{len(matrix)} modules)")
