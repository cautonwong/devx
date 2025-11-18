// backend/rust/01-basic-server/src/main.rs
use actix_web::{get, App, HttpResponse, HttpServer, Responder};

#[get("/")]
async fn hello() -> impl Responder {
    HttpResponse::Ok().body("Hello from Rust Basic Server!")
}

#[actix_web::main]
async fn main() -> std::io::Result<()> {
    let port = 3009; // Different port for this example
    println!("Basic server listening at http://localhost:{}", port);
    HttpServer::new(|| App::new().service(hello))
        .bind(("0.0.0.0", port))?
        .run()
        .await
}
