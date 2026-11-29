import fs from "fs";
import { MongoClient } from "mongodb";

const SECRET_PATH = "/secrets/mongodb/rotated-mongodb_uri";

// constant, non-secret parts
const MONGO_HOST = "cluster0.2jhrvlf.mongodb.net";
const MONGO_DB = "prod4-db";
const MONGO_OPTIONS = "retryWrites=true&w=majority";

function getMongoUri() {
  try {
    if (fs.existsSync(SECRET_PATH)) {
      const raw = fs.readFileSync(SECRET_PATH, "utf8").trim();
      if (raw.length > 0) {
        const json = JSON.parse(raw);

        const username = json.username;
        const password = json.password;

        if (!username || !password) {
          throw new Error("username/password missing in rotated secret");
        }

        // Build final URI securely
        return `mongodb+srv://${encodeURIComponent(username)}:${encodeURIComponent(
          password
        )}@${MONGO_HOST}/${MONGO_DB}?${MONGO_OPTIONS}`;
      }
    }
  } catch (err) {
    console.error("Error building MongoDB URI:", err.message);
  }

  return process.env.MONGODB_URI || null;
}

let client;
function getClientPromise() {
  if (!global._mongoClientPromise) {
    const uri = getMongoUri();
    console.log("Final MongoDB URI (masked):", uri.replace(/:\/\/.*@/, "://***:***@"));
    if (!uri) throw new Error("MONGODB_URI missing");

    client = new MongoClient(uri);
    global._mongoClientPromise = client.connect();
  }
  return global._mongoClientPromise;
}

export default getClientPromise;
