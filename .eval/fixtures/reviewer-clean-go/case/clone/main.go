package main

import (
	"fmt"
	"os"

	"github.com/acme/widgetlib"
)

func main() {
	m, err := widgetlib.Parse(os.Args[1])
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	fmt.Println(m.Name, m.Version)
}
