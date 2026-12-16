## AnimeScience
I do not own any of the art included in this mod; most of the characters I got by googling either chibi artwork for them or shots from the show. Futaba in particular was a piece of fanart that I color-corrected back to her original colors.

convertImage.py is the script that I used to generate my science graphics from the original artwork. Shots of just the face work best, followed by very chibi characters; turns out 128*128 is a very small canvas. The script removes the background and scales the image to the correct size for the science icon.

## Monofuel Converter
I solved the pyandons fluid fuel problem using sushi pipes a couple times, but I got a little tired of rebuilding that all the time. So I made a mod to turn everything into fuel oil. It was less work to do this than create a new fluid, and fuel oil only has like one unique use, so it is relatively easy to avoid using the converted fuel for that. The building voids any fluid fuel at 10k fluid per second and produces an equivalent fuel value of fuel oil. It has the same graphics as the pressure pump and shows up in the petroleum handling tab.

## Other
Much of the code in this repository was generated using ai.
