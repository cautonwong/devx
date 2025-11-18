// backend/rust/02-postgres-api/src/main.rs
use actix_web::{get, post, web, App, HttpResponse, HttpServer, Responder};
use serde::{Deserialize, Serialize};
use sqlx::postgres::{PgPoolOptions, PgRow};
use sqlx::{FromRow, Pool, Postgres, Row};
use std::env;
use dotenv::dotenv;

#[derive(Debug, FromRow, Serialize, Deserialize)]
struct User {
    id: i32,
    name: String,
    email: String,
}

#[derive(Debug, Deserialize)]
struct CreateUser {
    name: String,
    email: String,
}

async fn init_db(pool: &Pool<Postgres>) -> Result<(), sqlx::Error> {
    sqlx::query(
        r#"
        CREATE TABLE IF NOT EXISTS users (
            id SERIAL PRIMARY KEY,
            name VARCHAR(100) NOT NULL,
            email VARCHAR(100) UNIQUE NOT NULL
        );
        "#,
    )
    .execute(pool)
    .await?;
    println!("Database schema initialized.");
    Ok(())
}

#[get("/")]
async fn hello() -> impl Responder {
    HttpResponse::Ok().body("Hello from Rust PostgreSQL API!")
}

#[get("/users")]
async fn get_users(pool: web::Data<Pool<Postgres>>) -> impl Responder {
    match sqlx::query_as::<_, User>("SELECT id, name, email FROM users")
        .fetch_all(pool.get_ref())
        .await
    {
        Ok(users) => HttpResponse::Ok().json(users),
        Err(e) => {
            eprintln!("Error fetching users: {:?}", e);
            HttpResponse::InternalServerError().body("Error fetching users")
        }
    }
}

#[post("/users")]
async fn create_user(
    pool: web::Data<Pool<Postgres>>,
    user_data: web::Json<CreateUser>,
) -> impl Responder {
    match sqlx::query_as::<_, User>(
        "INSERT INTO users (name, email) VALUES ($1, $2) RETURNING id, name, email",
    )
    .bind(&user_data.name)
    .bind(&user_data.email)
    .fetch_one(pool.get_ref())
    .await
    {
        Ok(user) => HttpResponse::Created().json(user),
        Err(e) => {
            eprintln!("Error creating user: {:?}", e);
            if let Some(pg_err) = e.as_database_error() {
                if pg_err.code() == Some(std::borrow::Cow::Borrowed("23505")) { // Unique violation
                    return HttpResponse::Conflict().body("User with this email already exists");
                }
            }
            HttpResponse::InternalServerError().body("Error creating user")
        }
    }
}

#[actix_web::main]
async fn main() -> std::io::Result<()> {
    dotenv().ok(); // Load .env file if it exists

    let database_url = format!(
        "postgres://{}:{}@{}:{}/{}",
        env::var("DB_USER").unwrap_or_else(|_| "devuser".to_string()),
        env::var("DB_PASSWORD").unwrap_or_else(|_| "devpassword".to_string()),
        env::var("DB_HOST").unwrap_or_else(|_| "postgresql".to_string()),
        env::var("DB_PORT").unwrap_or_else(|_| "5432".to_string()),
        env::var("DB_NAME").unwrap_or_else(|_| "devdb".to_string()),
    );

    let pool = PgPoolOptions::new()
        .max_connections(5)
        .connect(&database_url)
        .await
        .expect("Failed to create Postgres pool.");

    println!("Successfully connected to PostgreSQL!");
    init_db(&pool).await.expect("Failed to initialize database.");

    let port = 3010; // Different port for this example
    println!("PostgreSQL API server listening at http://localhost:{}", port);

    HttpServer::new(move || {
        App::new()
            .app_data(web::Data::new(pool.clone())) // Pass database pool to application data
            .service(hello)
            .service(get_users)
            .service(create_user)
    })
    .bind(("0.0.0.0", port))?
    .run()
    .await
}
