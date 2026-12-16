#!/usr/bin/env -S /D/projects/chibiFactorioIcons/.venv/bin/python
from rembg import remove
from PIL import Image

# Open the JPEG
input_image = Image.open('input.jpg')

# Remove the background
output_image = remove(input_image)

# Find the bounding box of all non-transparent pixels
bbox = output_image.getbbox()

if bbox:
    # Crop away the empty transparent space
    output_image = output_image.crop(bbox)
    
    # Scale down proportionately so the longest side is 128 pixels
    output_image.thumbnail((128, 128), Image.Resampling.LANCZOS)
    
    # Create a perfectly square 128x128 transparent canvas
    final_icon = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
    
    # Calculate offsets to center the character on the new canvas
    x_offset = (128 - output_image.width) // 2
    y_offset = (128 - output_image.height) // 2
    
    # Paste the character into the center
    final_icon.paste(output_image, (x_offset, y_offset))
else:
    # Fallback if image was entirely empty
    final_icon = output_image.resize((128, 128))

# Save the final icon
final_icon.save('mikuruScience.png')