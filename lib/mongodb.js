import fs from "fs";
import { MongoClient } from "mongodb";

const SECRET_PATH = "/var/run/secrets/mongodb/mongodb_uri";

function readMongoUriFromFile() {
  try {
    if (fs.existsSync(SECRET_PATH)) {
      const raw = fs.readFileSync(SECRET_PATH, "utf8").trim();
      if (raw.length > 0) return raw;
    }
  } catch (err) {
    // log at debug level only
    console.error("Error reading secret file:", err.message);
  }
  return null;
}

const fileUri = readMongoUriFromFile();
const MONGODB_URI = fileUri || process.env.MONGODB_URI;

if (!MONGODB_URI) {
  throw new Error("MONGODB_URI is not set (ENV or mounted file)");
}

/* existing connection logic */
let client;
let clientPromise;

if (!global._mongoClientPromise) {
  client = new MongoClient(MONGODB_URI);
  global._mongoClientPromise = client.connect();
}

clientPromise = global._mongoClientPromise;

export default clientPromise;
