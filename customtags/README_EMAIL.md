# cf_email custom tag

HTML emails are built from **templates** and styled with **css/email.css**. The tag sends mail via your configured mail server (Application.cfc / mailsettings).

## Attributes

| Attribute | Default | Description |
|-----------|---------|-------------|
| `to` | (required) | Recipient email |
| `from` | `request.w` | Sender |
| `subject` | (required to send) | Subject line |
| `type` | `html` | `html` or `text` |
| **`donotsend`** | **`false`** | **`true` = build email but do not send (preview/test)** |
| `template` | `generic` | See templates below |
| `cc` | | CC recipients |
| `bcc` | | BCC recipients |
| `replyto` | | Reply-To |
| `failto` | `request.Mfailto` | Fail notification address |
| `siteName` | Video Hub | Used in header/footer |
| `siteUrl` | `request.absoluteURL` | Used in links |

Template-specific attributes: `videoTitle`, `videoUrl`, `videoThumbUrl`, `senderName`, `resetLink`, `userName`, `body`, `contactName`, `contactEmail`, `contactMessage`, `welcomeDisplayName`.

## Templates

- **video_share** – Shared video: `videoTitle`, `videoUrl`, `videoThumbUrl`, `senderName`
- **welcome** – New account: `welcomeDisplayName`
- **forgot_password** – Reset link: `resetLink`
- **password_reset** – Password changed: `userName`
- **contact** – Contact form to admin: `contactName`, `contactEmail`, `contactMessage`
- **contact_reply** – Auto-reply to sender: `contactName`
- **generic** – Custom: `body` (raw HTML)

## Minimal usage

```cfm
<cf_email to="user@example.com" subject="Welcome" template="welcome" welcomeDisplayName="Jane" />
```

Preview without sending:

```cfm
<cf_email to="test@example.com" subject="Test" template="video_share" videoTitle="My Video" videoUrl="https://..." donotsend="true" />
```

After calling the tag you can check `caller.emailSent` (true/false) and `caller.emailError` (if send failed).

## Where it’s used

1. **Tell a friend** – `user/tell_a_friend.cfm` (template `video_share`)
2. **Welcome (new account)** – `auth/register.cfm` (template `welcome`)
3. **Forgot password** – `auth/forgot_password.cfm` (template `forgot_password`)
4. **Password reset confirmation** – `auth/reset_password.cfm` (template `password_reset`)
5. **Contact us** – `contact.cfm` (templates `contact` + `contact_reply`)

## Database

Run the migration that adds `reset_token` and `reset_expires` to `users` for forgot/reset password to work.
