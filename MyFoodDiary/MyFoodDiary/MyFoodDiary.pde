
 // Dear Data 100 - My Food Diary
 // Progress version: seven purchases from my own spreadsheet.
 // Each circle represents one food or drink purchase.
 // The circle size represents the price.
 // Orange = online purchase, blue = in-person purchase.

float[] prices = {23.62, 16.98, 24.27, 23.16, 12.50, 7.95, 17.47};

String[] shops = {
  "McDonald's",
  "Oodles",
  "Cheat Meals",
  "Nandos",
  "Angel Inn Cafe",
  "Fruit and Veg Store",
  "KFC"
};

boolean[] online = {true, true, true, true, false, false, true};

void setup() {
  size(900, 550);
  background(18, 28, 48);

  // Draw the title.
  fill(255);
  textSize(27);
  textAlign(LEFT);
  text("My Food Diary", 35, 48);

  textSize(13);
  text("Seven purchases recorded from 20 to 26 October 2026", 36, 73);

  // Draw lines connecting the purchases in order.
  stroke(130, 145, 165);
  strokeWeight(2);

  for (int i = 0; i < prices.length - 1; i++) {
    line(95 + i * 115, 270,
         95 + (i + 1) * 115, 270);
  }

  // Draw a circle for every purchase.
  noStroke();

  for (int i = 0; i < prices.length; i++) {

    // Choose colour based on purchase method.
    if (online[i]) {
      fill(255, 178, 90); // Orange: online
    } else {
      fill(105, 205, 225); // Blue: in person
    }

    // Calculate the circle size using the purchase price.
    float diameter = starSize(prices[i]);

    // Calculate the horizontal position.
    float x = 95 + i * 115;

    // Draw the purchase circle.
    circle(x, 270, diameter);

    // Display the shop name and price.
    fill(255);
    textSize(12);
    textAlign(CENTER);

    text(shops[i], x, 325);
    text("GBP " + nf(prices[i], 0, 2), x, 345);
  }

  // Draw the legend.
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

// This method accepts a price and returns a circle diameter.
float starSize(float price) {
  return price * 2;
}
