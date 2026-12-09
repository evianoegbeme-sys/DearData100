import processing.sound.*;


import java.io.File;

// Dear Data 100 - My Food Diary
// Orange = online, blue = in person.
// Larger circles represent more money spent.

Table purchases;
File dataFile;

long lastModified = -1;
int lastCheck = 0;

float maximumPrice = 1;
float maximumDiameter = 50;

void setup() {
  size(1200, 800);

  // Locate the CSV file.
  dataFile = findDataFile();

  loadPurchases();
}

// Find the Data Collection folder.
File findDataFile() {

  File folder = new File(sketchPath());

  // Search parent folders for the dataset.
  while (folder != null) {

    File file = new File(
      folder, "Data Collection/Data.csv"
    );

    if (file.exists()) {
      println("CSV file found:");
      println(file.getAbsolutePath());
      return file;
    }

    folder = folder.getParentFile();
  }

  return null;
}

void draw() {
  background(18, 28, 48);

  // Check for saved changes every second.
  if (millis() - lastCheck >= 1000) {

    lastCheck = millis();

    if (dataFile == null || !dataFile.exists()) {
      dataFile = findDataFile();
    }

    if (dataFile != null && dataFile.exists()) {

      if (dataFile.lastModified() != lastModified) {
        loadPurchases();
      }
    }
  }

  // Draw the title.
  fill(255);
  textAlign(LEFT);
  textSize(30);
  text("My Food Diary", 35, 48);

  // Check whether data has been loaded.
  if (purchases == null) {
    textSize(16);
    text("Waiting for Data.csv...", 35, 85);
    return;
  }

  int total = purchases.getRowCount();

  textSize(15);
  text(total + " purchases recorded", 35, 78);

  if (total == 0) {
    text("No valid purchases found.", 35, 110);
    return;
  }

  // Automatically calculate the grid.
  int columns = ceil(sqrt(total * 1.5));
  int rows = ceil((float) total / columns);

  float spacingX = (width - 80.0) / columns;
  float spacingY = (height - 210.0) / rows;

  maximumDiameter = max(
    5, min(spacingX - 10, spacingY - 30)
  );

  // Draw connecting lines.
  stroke(130, 145, 165);
  strokeWeight(1);

  for (int i = 0; i < total - 1; i++) {

    int col = i % columns;
    int row = i / columns;

    if (col < columns - 1) {

      float x = 40 + spacingX / 2 + col * spacingX;
      float y = 110 + spacingY / 2 + row * spacingY;

      line(x, y, x + spacingX, y);
    }
  }

  // Draw the purchase circles.
  noStroke();

  for (int i = 0; i < total; i++) {

    TableRow purchase = purchases.getRow(i);

    String shopName = purchase.getString("Shop");
    String method = purchase.getString("Method");
    float price = purchase.getFloat("Price");

    int col = i % columns;
    int row = i / columns;

    float x = 40 + spacingX / 2 + col * spacingX;
    float y = 110 + spacingY / 2 + row * spacingY;

    // Choose the purchase colour.
    if (method.equalsIgnoreCase("Online")) {
      fill(255, 178, 90);
    } else {
      fill(105, 205, 225);
    }

    // Calculate and draw the circle.
    float diameter = starSize(price);

    circle(x, y, diameter);

    // Shorten long shop names.
    if (shopName.length() > 12) {
      shopName = shopName.substring(0, 10) + "...";
    }

    // Display shop name and price.
    fill(255);
    textAlign(CENTER);
    textSize(constrain(spacingX / 9, 8, 12));

    text(
      shopName,
      x,
      y + maximumDiameter / 2 + 10
    );

    text(
      "GBP " + nf(price, 0, 2),
      x,
      y + maximumDiameter / 2 + 21
    );
  }

  drawLegend();
}

// Load purchase observations from the CSV.
void loadPurchases() {

  if (dataFile == null || !dataFile.exists()) {
    println("ERROR: Data.csv not found.");
    return;
  }

  try {

    Table source = loadTable(
      dataFile.getAbsolutePath(),
      "header,csv"
    );

    if (source == null) {
      println("Unable to open CSV file.");
      return;
    }

    Table validPurchases = new Table();

    validPurchases.addColumn("Shop");
    validPurchases.addColumn("Method");
    validPurchases.addColumn("Price", Table.FLOAT);

    float highestPrice = 1;

    for (TableRow row : source.rows()) {

      // Read the required CSV columns.
      String shop = row.getString(2);
      String method = row.getString(4);
      String priceText = row.getString(5);

      // Ignore incomplete observations.
      if (shop == null || method == null ||
          priceText == null) {
        continue;
      }

      shop = shop.trim();
      method = method.trim();

      // Remove currency formatting.
      priceText = priceText.replace("£", "");
      priceText = priceText.replace(",", "");
      priceText = priceText.trim();

      float price = parseFloat(priceText);

      // Ignore empty or invalid prices.
      if (shop.length() == 0 ||
          Float.isNaN(price) ||
          Float.isInfinite(price) ||
          price < 0) {
        continue;
      }

      // Check the purchase method.
      if (!method.equalsIgnoreCase("Online") &&
          !method.equalsIgnoreCase("In person")) {
        continue;
      }

      // Store the valid purchase.
      TableRow newPurchase = validPurchases.addRow();

      newPurchase.setString("Shop", shop);
      newPurchase.setString("Method", method);
      newPurchase.setFloat("Price", price);

      highestPrice = max(highestPrice, price);
    }

    purchases = validPurchases;
    maximumPrice = highestPrice;

    // Remember when the CSV was last saved.
    lastModified = dataFile.lastModified();

    println("Data loaded successfully.");
    println(purchases.getRowCount() + " purchases loaded.");

  } catch (Exception e) {

    println("Unable to read CSV file.");
    println(e.getMessage());
  }
}

// Method that returns a circle diameter.
float starSize(float price) {

  return map(
    price, 0, maximumPrice, 5, maximumDiameter
  );
}

// Draw the legend.
void drawLegend() {

  textAlign(LEFT);
  textSize(14);

  fill(255, 178, 90);
  circle(40, height - 65, 15);

  fill(255);
  text("Online", 58, height - 60);

  fill(105, 205, 225);
  circle(160, height - 65, 15);

  fill(255);
  text("In person", 178, height - 60);

  text(
    "Larger circle = more money spent",
    35, height - 25
  );
}
