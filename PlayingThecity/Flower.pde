// Base class for everything that blooms in the garden.
// A flower is born, grows in, lives for a while and then shrinks away.
class Flower {
  protected float _x;
  protected float _y;
  protected float _size;
  protected color _color;
  protected int _age;
  protected int _lifespan;

  // Frames spent growing in and shrinking out
  protected int _growFrames = 5;
  protected int _fadeFrames = 10;

  Flower() {
    this(random(20, width - 20), random(20, height - 20));
  }

  Flower(float x, float y) {
    this._x = x;
    this._y = y;
    this._size = round(random(20, 100)); // Large flowers for a 1440p canvas
    this._age = 0;
    this._lifespan = FLOWER_LIFESPAN;
    this._color = color(random(255), random(255), random(255));
  }

  // Getters
  float getX() {
    return this._x;
  }

  float getY() {
    return this._y;
  }

  float getSize() {
    return this._size;
  }

  color getColor() {
    return this._color;
  }

  void setColor(color newColor) {
    this._color = newColor;
  }

  int getAge() {
    return this._age;
  }

  int getLifespan() {
    return this._lifespan;
  }

  String toString() {
    return "Flower(x: " + this._x + ", y: " + this._y + ", size: " +
      this._size + ", color: " + hex(this._color) + ", age: " +
      this._age + ", lifespan: " + this._lifespan + ")";
  }

  // Increment the age of the flower
  void update() {
    this._age += 1;
  }

  // True if this flower has reached (or exceeded) its lifespan
  boolean isWilted() {
    return this._age > this._lifespan;
  }

  // Size for the current frame: eases in while growing, eases out while wilting
  float currentSize() {
    float grow = constrain(this._age / (float) this._growFrames, 0, 1);
    float fade = constrain((this._lifespan - this._age) / (float) this._fadeFrames, 0, 1);
    float t = min(grow, fade);
    // Smoothstep easing so the motion feels organic
    t = t * t * (3 - 2 * t);
    return this._size * t;
  }

  // Default flower drawing: a simple circle
  void paint() {
    if (this.isWilted()) {
      return;
    }
    float s = currentSize();
    fill(this._color);
    noStroke();
    ellipse(this._x, this._y, s, s);
  }
}
