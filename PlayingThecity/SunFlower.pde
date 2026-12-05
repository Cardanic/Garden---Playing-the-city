// A flower that appears right where movement is detected.
class SunFlower extends Flower {
  protected PImage _img;

  SunFlower() {
    super();
    this._img = randomImage(flowerImages);
  }

  SunFlower(float x, float y) {
    super(x, y);
    this._img = randomImage(flowerImages);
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
