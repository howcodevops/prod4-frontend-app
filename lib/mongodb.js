import { MongoClient } from "mongodb";

let client;
let clientPromise;

if (!global._mongoClientPromise) {
  client = new MongoClient("mongodb+srv://uslnlnlner:lnln@cluster0.bnknknb.mongodb.net/demo?retryWrites=true&w=majority");
  global._mongoClientPromise = client.connect();
}

clientPromise = global._mongoClientPromise;

export default clientPromise;
