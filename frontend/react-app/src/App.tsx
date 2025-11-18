import { useState, useEffect } from 'react'
import { capitalize } from '@devx/ts-utils';
import './App.css'

interface Product {
  id: number;
  name: string;
  price: number;
  description?: string;
}

function App() {
  const [products, setProducts] = useState<Product[]>([]);
  const [loading, setLoading] = useState<boolean>(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const fetchProducts = async () => {
      try {
        // Assuming Node.js 03-full-api is running on port 3002
        // Or any other backend API that serves /products
        const response = await fetch('http://localhost:3002/products');
        if (!response.ok) {
          throw new Error(`HTTP error! status: ${response.status}`);
        }
        const data: Product[] = await response.json();
        setProducts(data);
      } catch (e: any) {
        setError(e.message);
      } finally {
        setLoading(false);
      }
    };

    fetchProducts();
  }, []);

  if (loading) {
    return <div>Loading products...</div>;
  }

  if (error) {
    return <div>Error: {error}</div>;
  }

  return (
    <div className="App">
      <h1>Product Catalog</h1>
      {products.length === 0 ? (
        <p>No products found. Make sure a backend API is running (e.g., Node.js 03-full-api on port 3002).</p>
      ) : (
        <ul>
          {products.map(product => (
            <li key={product.id}>
              <h2>{capitalize(product.name)}</h2>
              <p>Price: ${product.price.toFixed(2)}</p>
              {product.description && <p>{capitalize(product.description)}</p>}
            </li>
          ))}
        </ul>
      )}
    </div>
  )
}

export default App
