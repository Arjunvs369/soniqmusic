import sys
import os

try:
    from PIL import Image
except ImportError:
    import subprocess
    subprocess.check_call([sys.executable, "-m", "pip", "install", "Pillow"])
    from PIL import Image

def extract_glow(input_path, output_path):
    # Ensure directory exists
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    
    img = Image.open(input_path).convert("RGBA")
    datas = img.getdata()

    new_data = []
    for r, g, b, _ in datas:
        # Alpha is determined by the brightest channel
        a = max(r, g, b)
        if a == 0:
            new_data.append((0, 0, 0, 0))
        else:
            # Un-premultiply the color to get the true source color
            new_data.append((int(r * 255 / a), int(g * 255 / a), int(b * 255 / a), a))

    img.putdata(new_data)
    img.save(output_path, "PNG")

if __name__ == "__main__":
    input_file = "assets/images/ChatGPT Image Mar 4, 2026, 10_49_03 PM.png"
    output_file = "assets/logo/soniq_logo_transparent.png"
    print(f"Converting {input_file} to {output_file}...")
    extract_glow(input_file, output_file)
    print("Done!")
