
import processing.sound.*;
import java.io.File;

// Dear Data 100 - My Food Diary
// Orange = online, blue = in person.
// Larger circles represent more money spent.

// Background image
PImage backgroundImage;

// Data variables
Table purchases;
File dataFile;

long lastModified = -1;
int lastCheck = 0;

float maximumPrice = 1;
float maximumDiameter = 50;

// Sound objects
SoundFile arcadeSound;
SoundFile backgroundSound;
SoundFile rocketSound;

boolean musicMuted = false;

void setup() {
  size(1200, 800);

  // Load the background photograph.
  backgroundImage = loadImage(
    sketchPath("images/Boss.jpg")
  );

  // Locate and load the CSV file.
  dataFile = findDataFile();
  loadPurchases();

  // Load the sound effects.
  loadSounds();
}

void draw() {

  // Draw the background photograph.
  drawBackground();

  // Check for changes to the dataset.
  checkDataUpdates();

  // Draw the title.
  fill(255);
  textAlign(LEFT);
  textSize(30);
  text("My Food Diary", 35, 48);

  // Display keyboard controls.
  drawControls();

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

    text(shopName, x, y + maximumDiameter / 2 + 10);

    text(
      "GBP " + nf(price, 0, 2),
      x,
      y + maximumDiameter / 2 + 21
    );
  }

  drawLegend();
}

// Draw the background photograph.
void drawBackground() {

  // Default background if the image cannot be loaded.
  background(18, 28, 48);

  if (backgroundImage != null) {

    // Maintain the original image proportions.
    float scaleFactor = max(
      (float) width / backgroundImage.width,
      (float) height / backgroundImage.height
    );

    float imageWidth = backgroundImage.width * scaleFactor;
    float imageHeight = backgroundImage.height * scaleFactor;

    // Centre the photograph.
    float imageX = (width - imageWidth) / 2;
    float imageY = (height - imageHeight) / 2;

    // Darken the image to improve text readability.
    tint(130);

    image(
      backgroundImage,
      imageX,
      imageY,
      imageWidth,
      imageHeight
    );

    // Reset the tint for future images.
    noTint();
  }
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

// Check for saved changes every second.
void checkDataUpdates() {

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

// Draw the visualisation legend.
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

// Load audio files from the sounds folder.
void loadSounds() {

  // Arcade Retro Game Over - Mixkit.
  arcadeSound = loadSound(
    "mixkit-arcade-retro-game-over-213.wav"
  );

  // Cinematic Mystery Heartbeat - Epic Stock Media.
  backgroundSound = loadSound(
    "mixkit-cinematic-mystery-heartbeat-transition-492.wav"
  );

  // Fast Rocket Whoosh - Mixkit.
  rocketSound = loadSound(
    "mixkit-fast-rocket-whoosh-1714.wav"
  );

  // Set sound effect volumes.
  if (arcadeSound != null) {
    arcadeSound.amp(0.7);
  }

  if (rocketSound != null) {
    rocketSound.amp(0.7);
  }

  // Play background audio continuously.
  if (backgroundSound != null) {
    backgroundSound.amp(0.2);
    backgroundSound.loop();
  }
}

// Load sounds directly from the sketch folder.
SoundFile loadSound(String filename) {

  String path = sketchPath("sounds/" + filename);

  File soundFile = new File(path);

  if (!soundFile.exists()) {
    println("Sound file not found:");
    println(path);
    return null;
  }

  try {

    SoundFile sound = new SoundFile(
      this, soundFile.getAbsolutePath()
    );

    println("Sound loaded: " + filename);

    return sound;

  } catch (Exception e) {

    println("Unable to load sound: " + filename);
    println(e.getMessage());

    return null;
  }
}

// Keyboard interactions.
void keyPressed() {

  // Press 1 to play the arcade sound.
  if (key == '1' && arcadeSound != null) {
    arcadeSound.play();
  }

  // Press 2 to play the rocket sound.
  else if (key == '2' && rocketSound != null) {
    rocketSound.play();
  }

  // Press M to mute or unmute background audio.
  else if (key == 'm' || key == 'M') {

    if (backgroundSound != null) {

      musicMuted = !musicMuted;

      if (musicMuted) {
        backgroundSound.amp(0);
      } else {
        backgroundSound.amp(0.2);
      }
    }
  }
}

// Display keyboard controls.
void drawControls() {

  fill(200, 210, 225);
  textAlign(RIGHT);
  textSize(13);

  text(
    "1: Arcade sound  |  2: Rocket sound",
    width - 35, 45
  );

  if (backgroundSound == null) {

    text(
      "Background audio unavailable",
      width - 35, 70
    );

  } else if (musicMuted) {

    text(
      "M: Unmute background audio",
      width - 35, 70
    );

  } else {

    text(
      "M: Mute background audio",
      width - 35, 70
    );
  }

  textAlign(LEFT);
}

/*
 * IMAGE CREDITS
 *
 * File: Boss.jpg
 * Source: Personal photograph supplied by the student.
 * Photographer: To be confirmed.
 * Purpose: Background image for My Food Diary.
 * Brightness adjusted within Processing.
 */

/*
 * SOUND EFFECT CREDITS
 *
 * 1. Arcade Retro Game Over
 * File: mixkit-arcade-retro-game-over-213.wav
 * Source: Mixkit
 * Individual creator: Not identified
 *
 * 2. Cinematic Mystery Heartbeat Transition
 * File: mixkit-cinematic-mystery-heartbeat-transition-492.wav
 * Artist: Epic Stock Media (audio file metadata)
 * Source: Mixkit
 *
 * 3. Fast Rocket Whoosh
 * File: mixkit-fast-rocket-whoosh-1714.wav
 * Source: Mixkit
 * Individual creator: Not identified
 *
 * Source website:
 * https://mixkit.co/free-sound-effects/
 *
 * Licence: Mixkit Sound Effects Free License
 * https://mixkit.co/license/
 *
 * Purpose: Dear Data 100 academic project.
 *
 * Original audio files have not been edited.
 * Playback volume and looping are controlled
 * within Processing.
 */
