// Insects that arrive a moment after the flowers, attracted by them.
class GardenFlowers extends Flower {
  protected PImage _img;

  GardenFlowers() {
    super();
    this._img = randomImage(insectImages);
  }

  GardenFlowers(float x, float y) {
    super(x, y);
    this._img = randomImage(insectImages);
  }

  void paint() {
    if (this.isWilted()) {
      return;
    }
    float s = currentSize();
    imageMode(CENTER);
    image(this._img, this._x, this._y, s, s);
  }
}
