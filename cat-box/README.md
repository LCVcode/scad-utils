# Smart Cat Box Project

## Intro

This is my smart cat box project, which seeks to develop a mult-level outdoor
cat box which can keep multiple cats comfortable in winter conditions while
serving up data about the internal state of the system.  

## Project Site

This cat box will be located outdoors, immediately next to a deck which is
approximately three feet off the ground.  The cats often lounge under this
deck, the box should allow cats access to both the top and the bottom of the
deck.

## Key Design Points

Based on where the box is located and past experiences caring for outdoor
winter cats, the following items are key design points for this project:

1. Weather- and dog-proof food and water area
2. Food and water bowls easily accessible from the deck
3. Weather-proof, UV-stable electrical box accessible from the deck
4. Pass-through doors at ground level (minimum two doors so cats can pass
   through)
5. Access to food and water directly from within the box

## Secondary Goals

1. Cat door at deck level
2. Slanted root to help rain run off
3. Refilling an external bowl with rain water

## Components

### Microcontroller

The microcontroller is the heart of this whole project.  The following qualitites will be necessary to complete this project:

1. At least 2 I2C ports for two separate sensor chains
2. WiFi capabilities, ideally built-in for lower barrier to entry
3. Preferably low power usage
4. Stable for mutliple years of continuous use in an outdoor electrical box
   (tolerates thermal changes)
