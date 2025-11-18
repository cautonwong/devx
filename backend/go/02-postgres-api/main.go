// backend/go/02-postgres-api/main.go
package main

import (
	"context"
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"os"
	"strconv"
	"time"

	"github.com/jackc/pgx/v4"
	"github.com/jackc/pgx/v4/pgxpool"
)

type User struct {
	ID    int    `json:"id"`
	Name  string `json:"name"`
	Email string `json:"email"`
}

var pool *pgxpool.Pool

func main() {
	var err error
	connStr := fmt.Sprintf("postgres://%s:%s@%s:%s/%s",
		getEnv("DB_USER", "devuser"),
		getEnv("DB_PASSWORD", "devpassword"),
		getEnv("DB_HOST", "postgresql"),
		getEnv("DB_PORT", "5432"),
		getEnv("DB_NAME", "devdb"),
	)

	config, err := pgxpool.ParseConfig(connStr)
	if err != nil {
		log.Fatalf("Unable to parse connection string: %v\n", err)
	}

	// Set max connections and connection lifetime
	config.MaxConns = 10
	config.MaxConnLifetime = 5 * time.Minute

	pool, err = pgxpool.ConnectConfig(context.Background(), config)
	if err != nil {
		log.Fatalf("Unable to connect to database: %v\n", err)
	}
	defer pool.Close()

	// Test connection
	err = pool.Ping(context.Background())
	if err != nil {
		log.Fatalf("Unable to ping database: %v\n", err)
	}
	log.Println("Successfully connected to PostgreSQL!")

	// Initialize schema
	initDBSchema()

	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprintf(w, "Hello from Go PostgreSQL API!")
	})
	http.HandleFunc("/users", usersHandler)
	http.HandleFunc("/users/", userByIDHandler) // For GET /users/{id}

	port := "3007" // Different port for this example
	log.Printf("PostgreSQL API server listening at http://localhost:%s", port)
	log.Fatal(http.ListenAndServe(":"+port, nil))
}

func getEnv(key, defaultValue string) string {
	if value, exists := os.LookupEnv(key); exists {
		return value
	}
	return defaultValue
}

func initDBSchema() {
	_, err := pool.Exec(context.Background(), `
		CREATE TABLE IF NOT EXISTS users (
			id SERIAL PRIMARY KEY,
			name VARCHAR(100) NOT NULL,
			email VARCHAR(100) UNIQUE NOT NULL
		);
	`)
	if err != nil {
		log.Fatalf("Error initializing database schema: %v\n", err)
	}
	log.Println("Database schema initialized.")
}

func usersHandler(w http.ResponseWriter, r *http.Request) {
	switch r.Method {
	case "GET":
		getUsers(w, r)
	case "POST":
		createUser(w, r)
	default:
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
	}
}

func userByIDHandler(w http.ResponseWriter, r *http.Request) {
	if r.Method == "GET" {
		pathParts := pgx.ParseIdentifier(r.URL.Path)
		if len(pathParts) < 2 {
			http.Error(w, "Invalid URL", http.StatusBadRequest)
			return
		}
		idStr := pathParts[len(pathParts)-1]
		id, err := strconv.Atoi(idStr)
		if err != nil {
			http.Error(w, "Invalid user ID", http.StatusBadRequest)
			return
		}
		getUserByID(w, r, id)
	} else {
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
	}
}

func getUsers(w http.ResponseWriter, r *http.Request) {
	rows, err := pool.Query(context.Background(), "SELECT id, name, email FROM users")
	if err != nil {
		http.Error(w, fmt.Sprintf("Error querying users: %v", err), http.StatusInternalServerError)
		return
	}
	defer rows.Close()

	var users []User
	for rows.Next() {
		var u User
		if err := rows.Scan(&u.ID, &u.Name, &u.Email); err != nil {
			http.Error(w, fmt.Sprintf("Error scanning user: %v", err), http.StatusInternalServerError)
			return
		}
		users = append(users, u)
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(users)
}

func getUserByID(w http.ResponseWriter, r *http.Request, id int) {
	var u User
	err := pool.QueryRow(context.Background(), "SELECT id, name, email FROM users WHERE id = $1", id).Scan(&u.ID, &u.Name, &u.Email)
	if err != nil {
		if err == pgx.ErrNoRows {
			http.Error(w, "User not found", http.StatusNotFound)
		} else {
			http.Error(w, fmt.Sprintf("Error querying user: %v", err), http.StatusInternalServerError)
		}
		return
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(u)
}

func createUser(w http.ResponseWriter, r *http.Request) {
	var newUser User
	if err := json.NewDecoder(r.Body).Decode(&newUser); err != nil {
		http.Error(w, "Invalid request payload", http.StatusBadRequest)
		return
	}

	var id int
	err := pool.QueryRow(context.Background(),
		"INSERT INTO users (name, email) VALUES ($1, $2) RETURNING id",
		newUser.Name, newUser.Email).Scan(&id)
	if err != nil {
		if pgErr, ok := err.(*pgx.PgError); ok && pgErr.Code == "23505" { // Unique violation
			http.Error(w, "User with this email already exists", http.StatusConflict)
		} else {
			http.Error(w, fmt.Sprintf("Error creating user: %v", err), http.StatusInternalServerError)
		}
		return
	}
	newUser.ID = id

	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusCreated)
	json.NewEncoder(w).Encode(newUser)
}
