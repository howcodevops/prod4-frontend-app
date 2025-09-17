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

  const API_KEY = "123456789abcdef";

  return (
    <div>
      <h1>MongoDB Items New Reraly version : 1.25 + gitops CI {API_KEY}</h1>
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
