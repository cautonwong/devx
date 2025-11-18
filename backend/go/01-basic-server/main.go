// backend/go/01-basic-server/main.go
package main

import (
	"fmt"
	"log"
	"net/http"
)

func main() {
	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprintf(w, "Hello from Go Basic Server!")
	})

	port := "3006" // Different port for this example
	log.Printf("Basic server listening at http://localhost:%s", port)
	log.Fatal(http.ListenAndServe(":"+port, nil))
}
