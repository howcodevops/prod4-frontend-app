
import fs from "fs";
import { MongoClient } from "mongodb";

const SECRET_PATH = "/secrets/mongodb/rotated-mongodb_uri";

const MONGO_HOST = "cluster0.2jhrvlf.mongodb.net";
const MONGO_DB = "prod4-db";
const MONGO_OPTIONS = "retryWrites=true&w=majority";

function getMongoUri() {
  let raw;

  try {
    raw = fs.readFileSync(SECRET_PATH, "utf8").trim();
  } catch (err) {
    throw new Error(
      `Required MongoDB CSI secret cannot be read (${err.code || "unknown error"})`
    );
  }

  if (!raw) {
    throw new Error("MongoDB CSI secret is empty");
  }

  let credentials;

  try {
    credentials = JSON.parse(raw);
  } catch {
    throw new Error("MongoDB CSI secret contains invalid JSON");
  }

  const { username, password } = credentials;

  if (
    typeof username !== "string" ||
    !username ||
    typeof password !== "string" ||
    !password
  ) {
    throw new Error("MongoDB CSI secret has invalid credentials");
  }

  return `mongodb+srv://${encodeURIComponent(username)}:${encodeURIComponent(
    password
  )}@${MONGO_HOST}/${MONGO_DB}?${MONGO_OPTIONS}`;
}

const globalForMongo = globalThis;

function getClientPromise() {
  if (!globalForMongo._mongoClientPromise) {
    const uri = getMongoUri();

    const client = new MongoClient(uri, {
      serverSelectionTimeoutMS: 10000,
    });

    globalForMongo._mongoClientPromise = client.connect();
  }

  return globalForMongo._mongoClientPromise;
}

export default getClientPromise;
