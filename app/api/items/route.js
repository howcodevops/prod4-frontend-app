import getClientPromise from "../../../lib/mongodb";

export async function GET() {
  try {
    const client = await getClientPromise();
    const db = client.db("prod4-db");
    const collection = db.collection("users");
    const data = await collection.find({}).toArray();
    // console.log('this is client', client)  
    return new Response(JSON.stringify(data), {
      status: 200,
      headers: { "Content-Type": "application/json" },
    });
  } catch (error) {
    console.error(error);
    return new Response(
      JSON.stringify({ error: "Failed to fetch data from MongoDB" }),
      { status: 500, headers: { "Content-Type": "application/json" } }
    );
  }
}
