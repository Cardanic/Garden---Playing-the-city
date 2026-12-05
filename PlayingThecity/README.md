# Playing the City

An interactive garden made with [Processing](https://processing.org).
A camera watches the space, and wherever someone moves, flowers bloom.
A moment later, insects arrive to visit them. When the movement stops,
the garden goes quiet again.


![Playing the City](docs/playing-the-city.gif)

## How it works

- Each frame of the camera is compared with the previous one. Pixels whose
  color changed enough count as movement.
- Flowers (`SunFlower`) appear right away around each point of movement.
- Each point is remembered for a moment (`MotionEvent`), and then insects
  (`GardenFlowers`) appear in the same place.
- Every element grows in, lives for a few seconds and shrinks away.

All illustrations (background, flowers and insects) are my own.

## Run it

1. Install [Processing 4](https://processing.org/download) and the
   **Video** library (*Sketch → Import Library → Add Library…*).
2. Open `PlayingTheCity.pde` and press Run.

No camera? Click and drag the mouse to plant flowers.

> **Windows: "No such Gstreamer factory: appsink"?** Another copy of the
> GStreamer DLLs on your `PATH` (for example from an older Processing video
> library) can stop the camera from starting. Remove that folder from `PATH`
> and restart Processing.

| Key | Action |
| --- | --- |
| `d` | show / hide debug info and camera preview |
| `m` | mirror the camera on / off |
| `s` | save a screenshot to `screenshots/` |

You can change the camera, the number of flowers, how long they live and
the sensitivity in the *Settings* block at the top of `PlayingTheCity.pde`.

## Code structure

```
PlayingTheCity.pde   main sketch: camera, motion detection, garden
Flower.pde           base class: position, size, life cycle
SunFlower.pde        flower images
GardenFlowers.pde    insect images
```
