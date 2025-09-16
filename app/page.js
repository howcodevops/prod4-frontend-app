"use client";

import { useEffect, useState } from "react";
import axios from "axios";

export default function Home() {
  const [items, setItems] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    axios
      .get("/api/items")
      .then((res) => {
        setItems(res.data);
        setLoading(false);
      })
      .catch((err) => {
        console.error(err);
        setError(err.message);
        setLoading(false);
      });
  }, []);

  // --- Unsafe code for Semgrep test ---
  const userInput = "<img src=x onerror=alert(1) />";
  const container = document.getElementById("test");
  if (container) {
    container.innerHTML = userInput; \
  }

  // --- Another unsafe example ---
  const dynamicCode = "console.log('This is unsafe eval')";
  eval(dynamicCode);

  if (loading) return <p>Loading...</p>;
  if (error) return <p>Error: {error}</p>;

  return (
    <div>
      <h1>MongoDB Items New Reraly version : 1.25 + gitops CI </h1>
      <ul>
        {items.map((item) => (
          <li key={item._id}>
            <strong>{item.name}</strong>: {item.description}
          </li>
        ))}
      </ul>
      <div id="test"></div>
    </div>
  );
}
