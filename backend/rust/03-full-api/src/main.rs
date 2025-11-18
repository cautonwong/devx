// backend/rust/03-full-api/src/main.rs
use actix_web::{delete, get, post, put, web, App, HttpResponse, HttpServer, Responder};
use serde::{Deserialize, Serialize};
use std::sync::{Arc, Mutex};

#[derive(Debug, Serialize, Deserialize, Clone)]
struct Product {
    id: u32,
    name: String,
    price: f64,
    description: Option<String>,
}

// In-memory "database"
struct AppState {
    products: Mutex<Vec<Product>>,
    next_id: Mutex<u32>,
}

#[get("/")]
async fn hello() -> impl Responder {
    HttpResponse::Ok().body("Hello from Rust Full API!")
}

#[get("/products")]
async fn get_products(data: web::Data<Arc<AppState>>) -> impl Responder {
    let products = data.products.lock().unwrap();
    HttpResponse::Ok().json(&*products)
}

#[get("/products/{product_id}")]
async fn get_product(
    data: web::Data<Arc<AppState>>,
    path: web::Path<u32>,
) -> impl Responder {
    let product_id = path.into_inner();
    let products = data.products.lock().unwrap();
    if let Some(product) = products.iter().find(|p| p.id == product_id) {
        HttpResponse::Ok().json(product)
    } else {
        HttpResponse::NotFound().body("Product not found")
    }
}

#[post("/products")]
async fn create_product(
    data: web::Data<Arc<AppState>>,
    product: web::Json<Product>,
) -> impl Responder {
    let mut products = data.products.lock().unwrap();
    let mut next_id = data.next_id.lock().unwrap();

    let mut new_product = product.into_inner();
    new_product.id = *next_id;
    *next_id += 1;

    products.push(new_product.clone());
    HttpResponse::Created().json(new_product)
}

#[put("/products/{product_id}")]
async fn update_product(
    data: web::Data<Arc<AppState>>,
    path: web::Path<u32>,
    product: web::Json<Product>,
) -> impl Responder {
    let product_id = path.into_inner();
    let mut products = data.products.lock().unwrap();

    if let Some(p) = products.iter_mut().find(|p| p.id == product_id) {
        p.name = product.name.clone();
        p.price = product.price;
        p.description = product.description.clone();
        HttpResponse::Ok().json(p.clone())
    } else {
        HttpResponse::NotFound().body("Product not found")
    }
}

#[delete("/products/{product_id}")]
async fn delete_product(
    data: web::Data<Arc<AppState>>,
    path: web::Path<u32>,
) -> impl Responder {
    let product_id = path.into_inner();
    let mut products = data.products.lock().unwrap();

    let initial_len = products.len();
    products.retain(|p| p.id != product_id);

    if products.len() < initial_len {
        HttpResponse::NoContent().finish()
    } else {
        HttpResponse::NotFound().body("Product not found")
    }
}

#[actix_web::main]
async fn main() -> std::io::Result<()> {
    let app_state = Arc::new(AppState {
        products: Mutex::new(vec![
            Product { id: 1, name: "Laptop".to_string(), price: 1200.0, description: Some("Powerful laptop".to_string()) },
            Product { id: 2, name: "Mouse".to_string(), price: 25.0, description: Some("Wireless mouse".to_string()) },
            Product { id: 3, name: "Keyboard".to_string(), price: 75.0, description: Some("Mechanical keyboard".to_string()) },
        ]),
        next_id: Mutex::new(4),
    });

    let port = 3011; // Different port for this example
    println!("Full API server listening at http://localhost:{}", port);

    HttpServer::new(move || {
        App::new()
            .app_data(web::Data::from(app_state.clone())) // Pass app_state to application data
            .service(hello)
            .service(get_products)
            .service(get_product)
            .service(create_product)
            .service(update_product)
            .service(delete_product)
    })
    .bind(("0.0.0.0", port))?
    .run()
    .await
}
