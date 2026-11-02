// Dear Data 100 - My Food Diary
// First progress version: six purchases from my own spreadsheet.
// Each circle represents one purchase.

float[] prices = {23.62, 16.98, 24.27, 23.16, 12.50, 7.95};
String[] shops = {"McDonald's", "Oodles", "Cheat Meals", "Nandos", "Angel Inn Cafe", "Fruit and Veg Store"};
boolean[] online = {true, true, true, true, false, false};

void setup() {
  size(900, 550);
  background(18, 28, 48);

  fill(255);
  textSize(27);
  text("My Food Diary", 35, 48);
  textSize(13);
  text("Seven purchases recorded from 20 to 26 October 2026", 36, 73);

  // These lines show the order in which I made purchases.
  stroke(130, 145, 165);
  strokeWeight(2);
  for (int i = 0; i < prices.length - 1; i++) {
    line(95 + i * 140, 270, 95 + (i + 1) * 140, 270);
  }

  // Draw one circle for every purchase.
  noStroke();
  for (int i = 0; i < prices.length; i++) {
    if (online[i]) {
      fill(255, 178, 90); // Orange: online
    } else {
      fill(105, 205, 225); // Blue: in person
    }

    float diameter = starSize(prices[i]);
    circle(95 + i * 140, 270, diameter);

    fill(255);
    textSize(12);
    textAlign(CENTER);
    text(shops[i], 95 + i * 140, 325);
    text("GBP " + nf(prices[i], 0, 2), 95 + i * 140, 345);
  }

  // A simple legend to explain the colours.
  textAlign(LEFT);
  fill(255, 178, 90);
  circle(40, 430, 15);
  fill(255);
  text("Online", 58, 435);
  fill(105, 205, 225);
  circle(160, 430, 15);
  fill(255);
  text("In person", 178, 435);
  text("Larger circle = more money spent", 35, 475);
}

// This method accepts a price and returns the circle's diameter.
float starSize(float price) {
  return price * 2;
}
