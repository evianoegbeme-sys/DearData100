import processing.sound.*;
import java.io.File;

// Dear Data 100 - My Food Diary

// Background image
PImage backgroundImage;

// Data variables
Table purchases;
File dataFile;

long lastModified = -1;
int lastCheck = 0;

float maximumPrice = 1;
float maximumDiameter = 50;

// Purchase objects
ArrayList<Purchase> purchaseObjects = new ArrayList<Purchase>();

// Sound objects
SoundFile arcadeSound;
SoundFile backgroundSound;
SoundFile rocketSound;
SoundFile explosionSound;

boolean musicMuted = false;

// SCAMPER variables
boolean showLabels = true;
boolean sortedByPrice = false;

// Explosion variables
boolean exploding = false;
int explosionStart = 0;
int explosionDuration = 3000;

void setup() {

  size(1200, 800);

  // Load personal background image.
  backgroundImage = loadImage(
    sketchPath("images/Boss.jpg")
  );

  // Load purchase data.
  dataFile = findDataFile();
  loadPurchases();

  // Load sound effects.
  loadSounds();
}

void draw() {

  drawBackground();
  checkDataUpdates();

  // End the explosion after three seconds.
  if (exploding &&
      millis() - explosionStart >= explosionDuration) {

    exploding = false;
  }

  // Draw the title.
  fill(255);
  textAlign(LEFT);
  textSize(30);
  text("My Food Diary", 35, 48);

  drawControls();

  if (purchases == null) {
    textSize(16);
    text("Waiting for Data.csv...", 35, 85);
    return;
  }

  int total = purchaseObjects.size();

  textSize(15);
  text(total + " purchases recorded", 35, 78);

  if (total == 0) {
    text("No valid purchases found.", 35, 110);
    return;
  }

  // Calculate the grid layout.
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

  // Display each purchase object.
  for (int i = 0; i < total; i++) {

    int col = i % columns;
    int row = i / columns;

    float x = 40 + spacingX / 2 + col * spacingX;
    float y = 110 + spacingY / 2 + row * spacingY;

    Purchase purchase = purchaseObjects.get(i);

    purchase.display(x, y, spacingX, i);
  }

  drawLegend();
}

// Class representing an individual purchase.
class Purchase {

  String shopName;
  String method;
  float price;
  float speed;

  int purchaseColour;

  float currentX;
  float currentY;

  float explosionX;
  float explosionY;

  // Store the original position in the dataset.
  int originalPosition;

  // Constructor.
  Purchase(String shopName, String method, float price) {

    this.shopName = shopName;
    this.method = method;
    this.price = price;

    // Assign colour based on purchase method.
    if (method.equalsIgnoreCase("Online")) {

      purchaseColour = color(255, 178, 90);

    } else {

      purchaseColour = color(105, 205, 225);
    }

    // Assign movement speed based on price.
    if (price >= 50) {

      speed = 0.18;

    } else if (price >= 30) {

      speed = 0.09;

    } else if (price > 20) {

      speed = 0.035;

    } else {

      speed = 0;
    }
  }

  // Display the purchase.
  void display(float x, float y, float spacingX, int i) {

    float diameter = starSize(price);

    // Start from the original grid position.
    currentX = x;
    currentY = y;

    // Move purchases costing more than £20.
    if (speed > 0) {

      currentX = x + sin(frameCount * speed + i) * 10;

      currentY = y + cos(frameCount * speed + i) * 10;
    }

    noStroke();

    // Explode purchases costing £50 or more.
    if (price >= 50 && exploding) {

      drawExplosion();

    } else {

      fill(purchaseColour);
      circle(currentX, currentY, diameter);
    }

    // SCAMPER - Eliminate.
    // Only display labels when showLabels is true.
    if (showLabels) {

      // Shorten long shop names.
      String displayName = shopName;

      if (displayName.length() > 12) {

        displayName = displayName.substring(0, 10) + "...";
      }

      // Keep labels stationary for readability.
      fill(255);
      textAlign(CENTER);
      textSize(constrain(spacingX / 9, 8, 12));

      text(
        displayName,
        x,
        y + maximumDiameter / 2 + 10
      );

      text(
        "GBP " + nf(price, 0, 2),
        x,
        y + maximumDiameter / 2 + 21
      );
    }
  }

  // Remember the position where the explosion starts.
  void startExplosion() {

    explosionX = currentX;
    explosionY = currentY;
  }

  // Draw a simple particle explosion.
  void drawExplosion() {

    float progress = constrain(
      (millis() - explosionStart) /
      (float) explosionDuration,
      0, 1
    );

    // Gradually increase the explosion distance.
    float distance = map(progress, 0, 1, 0, 45);

    // Gradually fade the particles.
    float transparency = map(progress, 0, 1, 255, 0);

    noStroke();
    fill(purchaseColour, transparency);

    // Draw 12 expanding particles.
    for (int i = 0; i < 12; i++) {

      float angle = TWO_PI * i / 12;

      float particleX =
        explosionX + cos(angle) * distance;

      float particleY =
        explosionY + sin(angle) * distance;

      circle(
        particleX,
        particleY,
        7 * (1 - progress)
      );
    }
  }
}

// Mouse interaction.
void mousePressed() {

  // Prevent repeated explosions while one is active.
  if (exploding) {
    return;
  }

  boolean expensivePurchaseFound = false;

  // Find purchases costing £50 or more.
  for (Purchase purchase : purchaseObjects) {

    if (purchase.price >= 50) {

      purchase.startExplosion();

      expensivePurchaseFound = true;
    }
  }

  // Start the explosion and play the sound once.
  if (expensivePurchaseFound) {

    exploding = true;
    explosionStart = millis();

    if (explosionSound != null) {

      explosionSound.play();
    }
  }
}

// SCAMPER - Rearrange.
// Sort purchases from cheapest to most expensive.
void sortPurchasesByPrice() {

  for (int i = 0; i < purchaseObjects.size() - 1; i++) {

    for (int j = 0; j < purchaseObjects.size() - 1 - i; j++) {

      Purchase first = purchaseObjects.get(j);
      Purchase second = purchaseObjects.get(j + 1);

      // Swap the purchases if they are in the wrong order.
      if (first.price > second.price) {

        purchaseObjects.set(j, second);
        purchaseObjects.set(j + 1, first);
      }
    }
  }
}

// Restore the original order of the dataset.
void restoreOriginalOrder() {

  for (int i = 0; i < purchaseObjects.size() - 1; i++) {

    for (int j = 0; j < purchaseObjects.size() - 1 - i; j++) {

      Purchase first = purchaseObjects.get(j);
      Purchase second = purchaseObjects.get(j + 1);

      if (first.originalPosition > second.originalPosition) {

        purchaseObjects.set(j, second);
        purchaseObjects.set(j + 1, first);
      }
    }
  }
}

// Draw the background photograph.
void drawBackground() {

  background(18, 28, 48);

  if (backgroundImage != null &&
      backgroundImage.width > 0 &&
      backgroundImage.height > 0) {

    // Maintain the original image proportions.
    float scaleFactor = max(
      (float) width / backgroundImage.width,
      (float) height / backgroundImage.height
    );

    float imageWidth =
      backgroundImage.width * scaleFactor;

    float imageHeight =
      backgroundImage.height * scaleFactor;

    float imageX = (width - imageWidth) / 2;
    float imageY = (height - imageHeight) / 2;

    // Darken the image.
    tint(130);

    image(
      backgroundImage,
      imageX,
      imageY,
      imageWidth,
      imageHeight
    );

    noTint();
  }
}

// Find the Data Collection folder.
File findDataFile() {

  File folder = new File(sketchPath());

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

    ArrayList<Purchase> newObjects =
      new ArrayList<Purchase>();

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

      // Ignore invalid prices.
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

      // Create an individual purchase object.
      Purchase purchase = new Purchase(
        shop, method, price
      );

      // Remember its original position.
      purchase.originalPosition = newObjects.size();

      newObjects.add(purchase);

      highestPrice = max(highestPrice, price);
    }

    purchases = validPurchases;
    purchaseObjects = newObjects;

    maximumPrice = highestPrice;

    // Reset explosions when the dataset changes.
    exploding = false;

    // Keep the selected sorting mode after a data update.
    if (sortedByPrice) {

      sortPurchasesByPrice();
    }

    lastModified = dataFile.lastModified();

    println("Data loaded successfully.");
    println(purchaseObjects.size() + " purchases loaded.");

  } catch (Exception e) {

    println("Unable to read CSV file.");
    println(e.getMessage());
  }
}

// Return a circle diameter based on price.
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

  // Movement instructions.
  textSize(13);

  text(
    "Over GBP 20: Slow",
    350, height - 60
  );

  text(
    "GBP 30+: Fast",
    550, height - 60
  );

  text(
    "GBP 50+: Very fast",
    750, height - 60
  );

  text(
    "Click anywhere to explode purchases of GBP 50 or more",
    350, height - 25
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

  // Epic Impact Afar Explosion - Mixkit.
  explosionSound = loadSound(
    "mixkit-epic-impact-afar-explosion-2782.wav"
  );

  // Set sound effect volumes.
  if (arcadeSound != null) {

    arcadeSound.amp(0.7);
  }

  if (rocketSound != null) {

    rocketSound.amp(0.7);
  }

  if (explosionSound != null) {

    explosionSound.amp(0.7);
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

  // SCAMPER - Eliminate.
  // Press H to hide or show purchase labels.
  else if (key == 'h' || key == 'H') {

    showLabels = !showLabels;
  }

  // SCAMPER - Rearrange.
  // Press S to change the purchase order.
  else if (key == 's' || key == 'S') {

    sortedByPrice = !sortedByPrice;

    // Cancel any active explosion before rearranging.
    exploding = false;

    if (sortedByPrice) {

      sortPurchasesByPrice();

    } else {

      restoreOriginalOrder();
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
    width - 35, 25
  );

  if (backgroundSound == null) {

    text(
      "Background audio unavailable",
      width - 35, 45
    );

  } else if (musicMuted) {

    text(
      "M: Unmute background audio",
      width - 35, 45
    );

  } else {

    text(
      "M: Mute background audio",
      width - 35, 45
    );
  }

  // Display the current label visibility.
  if (showLabels) {

    text(
      "H: Hide purchase labels",
      width - 35, 65
    );

  } else {

    text(
      "H: Show purchase labels",
      width - 35, 65
    );
  }

  // Display the current sorting mode.
  if (sortedByPrice) {

    text(
      "S: Restore original order",
      width - 35, 85
    );

  } else {

    text(
      "S: Sort from cheapest to most expensive",
      width - 35, 85
    );
  }

  textAlign(LEFT);
}

/*
 * IMAGE CREDITS
 *
 * File: Boss.jpg
 * Source: Picture supplied by myself.
 * Purpose: Background image for My Food Diary and to personalise.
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
 * 4. Epic Impact Afar Explosion
 * File: mixkit-epic-impact-afar-explosion-2782.wav
 * Source: Mixkit
 * Individual creator: Not identified
 * Used when purchases of GBP 50 or more explode.
 *
 * Source website:
 * https://mixkit.co/free-sound-effects/
 *
 * Licence: Mixkit Sound Effects Free License
 * https://mixkit.co/license/
 */
 
 
 /*
 * DEVELOPMENT ACKNOWLEDGEMENTS
 *
 * University Lecture Materials
 * City St George's, University of London.
 * IN1007 Creative Coding lecture notes, example sketches
 * and supporting files provided through Moodle.
 * Used to support my understanding of data visualisation,
 * classes, objects, animation, images and sound.
 * https://moodle4.city.ac.uk/
 *
 * W3Schools
 * Used to support my understanding of Java programming
 * concepts, syntax and methods.
 * https://www.w3schools.com/
 *
 * YouTube
 * Used programming tutorials to support my learning
 * and understanding during development.
 * https://www.youtube.com/
 *
 * ChatGPT (OpenAI)
 * Used to review, debug, generate and improve sections
 * of code, resolve errors, improve efficiency, implement
 * interactive features and connect my CSV data to Processing.
 * https://chatgpt.com/
 *
 * The data collection, project theme and creative
 * design decisions were my own.
 */
