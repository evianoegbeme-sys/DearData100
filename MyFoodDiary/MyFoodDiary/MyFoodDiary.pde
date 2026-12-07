
// Dear Data 100 - My Food Diary
// Each circle represents one purchase.
// Orange = online, blue = in person.
// Larger circles represent more money spent.

float[] prices = {
  33.54, 15.20, 14.45, 15.20, 3.40, 3.50,
  19.65, 24.95, 11.86, 17.62, 23.62, 16.98,
  24.27, 23.16, 12.50, 7.95, 17.47, 17.47,
  23.99, 18.05, 22.18, 101.00, 23.46, 3.00,
  11.00, 11.00
};

String[] shops = {
  "Rosters",
  "Boxpark",
  "Boxpark",
  "Boxpark",
  "Student Union",
  "Student Union",
  "Popeyes Chicken",
  "Five Guys",
  "Eden's Cottage",
  "KFC",
  "McDonald's",
  "Oodles",
  "Cheat Meals",
  "Nandos",
  "Angel Inn Cafe",
  "Fruit and Veg Store",
  "KFC",
  "KFC",
  "Wingstop",
  "McDonald's",
  "Deluxe Manna",
  "Rakkas",
  "GDK",
  "Fruit and Veg Store",
  "Manor Kebab",
  "Manor Kebab",
  "Manor Kebab"
};

boolean[] online = {
  true, false, false, false, false, false,
  false, false, true, true, true, true,
  true, true, false, false, true, true,
  true, true, true, false, true, false,
  false, false
};

void setup() {
  size(900, 700);
  background(18, 28, 48);

  // Draw the title.
  fill(255);
  textSize(27);
  textAlign(LEFT);
  text("My Food Diary", 35, 48);

  textSize(13);
  text(prices.length + " purchases recorded", 36, 73);

  // Arrange purchases into rows.
  int columns = 7;
  float spacingX = 115;
  float spacingY = 125;

  // Draw connecting lines.
  stroke(130, 145, 165);
  strokeWeight(2);

  for (int i = 0; i < prices.length - 1; i++) {
    int col = i % columns;
    int row = i / columns;

    if (col < columns - 1) {
      float x1 = 95 + col * spacingX;
      float x2 = x1 + spacingX;
      float y = 170 + row * spacingY;

      line(x1, y, x2, y);
    }
  }

  // Draw the purchase circles.
  noStroke();

  for (int i = 0; i < prices.length; i++) {

    int col = i % columns;
    int row = i / columns;

    float x = 95 + col * spacingX;
    float y = 170 + row * spacingY;

    // Choose colour.
    if (online[i]) {
      fill(255, 178, 90);
    } else {
      fill(105, 205, 225);
    }

    // Calculate circle size.
    float diameter = starSize(prices[i]);

    // Draw the circle.
    circle(x, y, diameter);

    // Display shop name and price.
    fill(255);
    textSize(12);
    textAlign(CENTER);

    String shopName = shops[i];

    if (shopName.length() > 14) {
      shopName = shopName.substring(0, 12) + "...";
    }

    text(shopName, x, y + 40);
    text("GBP " + nf(prices[i], 0, 2), x, y + 60);
  }

  // Draw the legend.
  textAlign(LEFT);

  fill(255, 178, 90);
  circle(40, 640, 15);

  fill(255);
  text("Online", 58, 645);

  fill(105, 205, 225);
  circle(160, 640, 15);

  fill(255);
  text("In person", 178, 645);

  text("Larger circle = more money spent", 35, 675);
}

// Method that returns a circle diameter.
float starSize(float price) {
  return price * 1.5;
}
