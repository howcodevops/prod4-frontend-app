import fs from "fs";
import { MongoClient } from "mongodb";

const SECRET_PATH = "/var/run/secrets/mongodb/mongodb_uri";

// Lazy loader: only resolve URI when needed
function getMongoUri() {
  try {
    if (fs.existsSync(SECRET_PATH)) {
      const raw = fs.readFileSync(SECRET_PATH, "utf8").trim();
      if (raw.length > 0) return raw;
    }
  } catch (err) {
    console.error("Error reading secret file:", err.message);
  }

  return process.env.MONGODB_URI || null;
}

let client;
let clientPromise;

/**
 * Get a MongoDB client promise (lazy initialized).
 * This way, we don’t fail at module import time if MONGODB_URI isn’t set.
 */
function getClientPromise() {
  if (!global._mongoClientPromise) {
    const uri = getMongoUri();

    if (!uri) {
      throw new Error("❌ MONGODB_URI is not defined (env var or secret file missing)");
    }

    client = new MongoClient(uri);
    global._mongoClientPromise = client.connect();
  }

  return global._mongoClientPromise;
}

export default getClientPromise;
