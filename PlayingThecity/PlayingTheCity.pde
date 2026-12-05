/**
 * Playing the City
 *
 * An interactive garden: a camera watches the space and wherever there is
 * movement, flowers bloom. A moment later, insects arrive to visit them.
 *
 * Keys:
 *   d  show / hide debug info and camera preview
 *   m  mirror the camera on / off
 *   s  save a screenshot to /screenshots
 *
 * Without a camera you can drag the mouse to plant flowers.
 */

import processing.video.*;
import java.util.ArrayList;

// ---------- Settings ----------
final int CAMERA_INDEX = -1;        // -1 = default camera, or a number from Capture.list()
final int MAX_FLOWERS = 500;        // Upper limit of flowers on screen
final int FLOWER_LIFESPAN = 20;    // Frames a flower lives (about 4 s at 24 fps)
final int INSECT_DELAY = 10;        // Frames between a flower and its insects
final float MOTION_THRESHOLD = 20;  // Color difference that counts as movement
final int MOTION_STEP = 10;         // Check every Nth pixel of the camera
final String BACKGROUND_FILE = "background4.png";

// ---------- State ----------
ArrayList<Flower> flowers = new ArrayList<Flower>();
ArrayList<MotionEvent> motionEvents = new ArrayList<MotionEvent>();
PImage gardenBackground;
PImage[] flowerImages;
PImage[] insectImages;

Capture video;
PImage previousFrame;
boolean cameraAvailable = false;

boolean showDebug = true;
boolean mirrorCamera = true;

// A place where movement happened, waiting for its insects to arrive
class MotionEvent {
  float x, y;
  int creationFrame;

  MotionEvent(float x, float y, int frame) {
    this.x = x;
    this.y = y;
    this.creationFrame = frame;
  }

  boolean shouldCreateGardenFlowers(int currentFrame) {
    return (currentFrame - creationFrame) >= INSECT_DELAY;
  }
}

void setup() {
  size(2560, 1440);  // P2D draws with the GPU: much faster with many images
  frameRate(12);

  gardenBackground = loadImage(BACKGROUND_FILE);
  // background() needs an image of exactly the canvas size
  if (gardenBackground.width != width || gardenBackground.height != height) {
    gardenBackground.resize(width, height);
  }

  // Load every image once, instead of once per flower
  flowerImages = loadNumberedImages("flower", 9);
  insectImages = loadNumberedImages("insect", 6);

  initializeCamera();
}

PImage[] loadNumberedImages(String prefix, int count) {
  PImage[] imgs = new PImage[count];
  for (int i = 0; i < count; i++) {
    imgs[i] = loadImage(prefix + (i + 1) + ".png");
  }
  return imgs;
}

PImage randomImage(PImage[] imgs) {
  return imgs[floor(random(imgs.length))];
}

void initializeCamera() {
  try {
    String[] cameras = Capture.list();
    println("Found " + cameras.length + " camera(s):");
    for (int i = 0; i < cameras.length; i++) {
      println(i + ": " + cameras[i]);
    }

    if (CAMERA_INDEX < 0 || cameras.length == 0) {
      video = new Capture(this);
      println("Using the default camera");
    } else {
      int index = constrain(CAMERA_INDEX, 0, cameras.length - 1);
      video = new Capture(this, cameras[index]);
      println("Using camera " + index + ": " + cameras[index]);
    }
    video.start();
    cameraAvailable = true;
  }
  catch (Exception e) {
    println("Camera initialization failed: " + e.getMessage());
    println("Drag the mouse to plant flowers instead.");
  }
}

void draw() {
  background(gardenBackground);

  if (cameraAvailable && video.available()) {
    video.read();
    detectMotionAndCreateFlowers();
  }

  // Insects arrive a little after the flowers
  for (int i = motionEvents.size() - 1; i >= 0; i--) {
    MotionEvent event = motionEvents.get(i);
    if (event.shouldCreateGardenFlowers(frameCount)) {
      createGardenFlowersAt(event.x, event.y);
      motionEvents.remove(i);
    }
  }

  // Paint, age and remove flowers
  for (int i = flowers.size() - 1; i >= 0; i--) {
    Flower flr = flowers.get(i);
    flr.paint();
    flr.update();
    if (flr.isWilted()) {
      flowers.remove(i);
    }
  }

  if (showDebug) {
    drawDebug();
  }
}

void drawDebug() {
  if (cameraAvailable && video.width > 0) {
    imageMode(CORNER);
    image(video, width - 400, 10, 380, 285);
  }

  imageMode(CORNER);
  noStroke();
  fill(255, 200);
  rect(10, 10, 520, 110);

  textSize(20);
  textAlign(LEFT, TOP);
  fill(0);
  if (cameraAvailable) {
    text("Camera mode: move in front of the camera", 20, 20);
  } else {
    fill(200, 0, 0);
    text("No camera: drag the mouse to plant flowers", 20, 20);
  }
  fill(0);
  text("Flowers: " + flowers.size() + " / " + MAX_FLOWERS, 20, 45);
  text("Insects on their way: " + motionEvents.size(), 20, 70);
  text("FPS: " + nf(frameRate, 1, 1) + "   mirror: " + (mirrorCamera ? "on" : "off"), 20, 95);
}

void detectMotionAndCreateFlowers() {
  if (previousFrame == null || previousFrame.width != video.width) {
    previousFrame = createImage(video.width, video.height, RGB);
    previousFrame.copy(video, 0, 0, video.width, video.height, 0, 0, video.width, video.height);
    return;
  }

  video.loadPixels();
  previousFrame.loadPixels();

  for (int x = 0; x < video.width; x += MOTION_STEP) {
    for (int y = 0; y < video.height; y += MOTION_STEP) {
      int loc = x + y * video.width;

      color c1 = video.pixels[loc];
      color c2 = previousFrame.pixels[loc];
      float diff = dist(red(c1), green(c1), blue(c1), red(c2), green(c2), blue(c2));

      if (diff > MOTION_THRESHOLD) {
        float mappedX = map(x, 0, video.width, 0, width);
        if (mirrorCamera) {
          mappedX = width - mappedX;
        }
        float mappedY = map(y, 0, video.height, 0, height);
        plantAt(mappedX, mappedY);
      }
    }
  }

  previousFrame.copy(video, 0, 0, video.width, video.height, 0, 0, video.width, video.height);
}

// Flowers now, insects later
void plantAt(float x, float y) {
  createSunFlowersAt(x, y);
  motionEvents.add(new MotionEvent(x, y, frameCount));
}

void createSunFlowersAt(float x, float y) {
  int numNewFlowers = floor(random(1, 9));
  for (int i = 0; i < numNewFlowers && flowers.size() < MAX_FLOWERS; i++) {
    float flowerX = constrain(x + random(-150, 150), 0, width);
    float flowerY = constrain(y + random(-150, 150), 0, height);
    flowers.add(new SunFlower(flowerX, flowerY));
  }
}

void createGardenFlowersAt(float x, float y) {
  int numNewFlowers = floor(random(1, 6));
  for (int i = 0; i < numNewFlowers && flowers.size() < MAX_FLOWERS; i++) {
    float flowerX = constrain(x + random(-150, 150), 0, width);
    float flowerY = constrain(y + random(-150, 150), 0, height);
    flowers.add(new GardenFlowers(flowerX, flowerY));
  }
}

// Plant with the mouse (useful without a camera, or to test)
void mouseDragged() {
  if (frameCount % 2 == 0) {
    plantAt(mouseX, mouseY);
  }
}

void mousePressed() {
  plantAt(mouseX, mouseY);
}

void keyPressed() {
  if (key == 'd' || key == 'D') {
    showDebug = !showDebug;
  } else if (key == 'm' || key == 'M') {
    mirrorCamera = !mirrorCamera;
  } else if (key == 's' || key == 'S') {
    saveFrame("screenshots/garden-####.png");
    println("Screenshot saved");
  }
}
