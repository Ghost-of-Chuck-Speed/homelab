package main

import (
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"log"
	"net/http"
	"os"

	"github.com/emersion/go-message/mail"
	"github.com/emersion/go-smtp"
)

type Backend struct{}

func (b *Backend) NewSession(_ *smtp.Conn) (smtp.Session, error) {
	return &Session{}, nil
}

type Session struct {
	from string
	to   []string
}

func (s *Session) AuthPlain(username, password string) error { return nil }

func (s *Session) Mail(from string, _ *smtp.MailOptions) error {
	s.from = from
	return nil
}

func (s *Session) Rcpt(to string, _ *smtp.RcptOptions) error {
	s.to = append(s.to, to)
	return nil
}

func (s *Session) Reset()        {}
func (s *Session) Logout() error { return nil }

func (s *Session) Data(r io.Reader) error {
	mr, err := mail.CreateReader(r)
	if err != nil {
		return err
	}

	subject, _ := mr.Header.Subject()

	var htmlBody, textBody string
	for {
		p, err := mr.NextPart()
		if err == io.EOF {
			break
		}
		if err != nil {
			break
		}
		body, _ := io.ReadAll(p.Body)
		kind, _, _ := p.Header.(*mail.InlineHeader).ContentType()
		switch kind {
		case "text/html":
			htmlBody = string(body)
		case "text/plain":
			textBody = string(body)
		}
	}

	return sendResend(s.to, subject, htmlBody, textBody)
}

func sendResend(to []string, subject, html, text string) error {
	payload := map[string]interface{}{
		"from":    os.Getenv("FROM_ADDRESS"),
		"to":      to,
		"subject": subject,
		"html":    html,
		"text":    text,
	}

	body, _ := json.Marshal(payload)
	req, _ := http.NewRequest("POST", "https://api.resend.com/emails", bytes.NewReader(body))
	req.Header.Set("Authorization", "Bearer "+os.Getenv("RESEND_API_KEY"))
	req.Header.Set("Content-Type", "application/json")

	resp, err := http.DefaultClient.Do(req)
	if err != nil {
		return err
	}
	defer resp.Body.Close()

	if resp.StatusCode >= 400 {
		b, _ := io.ReadAll(resp.Body)
		return fmt.Errorf("resend error: %s", b)
	}

	log.Printf("Email sent to %v subject: %s", to, subject)
	return nil
}

func main() {
	b := &Backend{}
	s := smtp.NewServer(b)
	s.Addr = ":25"
	s.Domain = "localhost"
	s.AllowInsecureAuth = true

	log.Println("SMTP relay listening on port 25")
	if err := s.ListenAndServe(); err != nil {
		log.Fatal(err)
	}
}
