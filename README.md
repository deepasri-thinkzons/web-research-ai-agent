# Researchly – Google OAuth & Flutter UI Implementation

## 1. Overview

Researchly is a Flutter-based Web Research AI Agent that helps users conduct web research, track research activities, and explore structured AI-generated reports through an interactive interface.

The application integrates Google OAuth authentication through Supabase and uses a modern, responsive Flutter UI.

## 2. Google OAuth Authentication

### Technology Stack
- Flutter
- Dart
- Supabase Flutter
- Google OAuth 2.0
- Supabase Authentication

### Authentication Workflow

1. The user opens the Researchly application.
2. The user selects **Continue with Google**.
3. Supabase initiates Google OAuth authentication.
4. Google displays the account-selection and consent interface.
5. After successful authentication, the user is redirected to the configured application callback.
6. Supabase establishes the authenticated session.
7. The application retrieves the authenticated user's profile information.
8. The user is navigated to the authenticated application interface.

### Configuration

**Google Cloud Console**
- Create or select a Google Cloud project.
- Configure the OAuth consent screen.
- Create OAuth 2.0 credentials.
- Add the Supabase callback URL as an authorized redirect URI.

**Supabase Dashboard**
- Open Authentication → Providers → Google.
- Enable Google authentication.
- Configure the Google Client ID and Client Secret.
- Configure the application redirect URLs under Authentication → URL Configuration.

**Flutter Environment Configuration**

Keep the Supabase project URL and publishable key in the local environment configuration. Do not commit credentials or private keys to GitHub.

Example configuration:

```json
{
  "SUPABASE_URL": "YOUR_SUPABASE_PROJECT_URL",
  "SUPABASE_PUBLISHABLE_KEY": "YOUR_SUPABASE_PUBLISHABLE_KEY"
}
```

### User Profile

After successful Google authentication, the application can display:
- Google profile picture
- User's full name
- Email address
- Account information
- Editable profile details, where supported

## 3. Flutter UI Implementation

Researchly uses a modern interface with an aqua and purple visual identity, responsive layouts, structured content sections, and interactive components.

### Application Pages

| Page | Purpose |
|---|---|
| Landing Page | Introduces Researchly and its capabilities. |
| Home Page | Provides the main application dashboard. |
| Sign-In Page | Supports Google OAuth authentication. |
| Profile Page | Displays user information and account details. |
| Research Works Page | Displays previous research activities and history. |
| Research Page | Accepts research questions and initiates research. |
| Workflow Page | Explains the research process through five stages. |
| Reports Page | Organizes completed research reports. |
| Report View Page | Presents research findings through interactive insight cards. |

### UI Design Features

- Responsive Flutter layouts for different screen sizes.
- Aqua and purple visual theme.
- Modern cards with rounded corners and structured spacing.
- Interactive navigation between application pages.
- Animated transitions and visual feedback.
- Organized report presentation.
- Clear typography and readable content hierarchy.

### Research Workflow Visualization

The workflow is organized into five stages:

1. **Question** – Understands the user's research question.
2. **Search** – Collects relevant information from the web.
3. **Verify** – Checks the relevance of collected information.
4. **Synthesize** – Organizes findings into a structured report.
5. **Report** – Presents the completed research output.

### Research Report Interface

The report interface is designed to present:
- Research question
- Key research highlights
- Detailed findings
- Supporting sources
- Interactive insight cards
- PDF export and sharing options, where supported

## 4. Backend Integration

The Flutter application communicates with the FastAPI backend hosted on Render.

**Backend API:**

https://web-research-ai-agent-api.onrender.com

The application uses the backend for research operations and research-history integration.

Supabase is also used for authentication and query-history storage.

## 5. Running the Flutter Application

Navigate to the Flutter project directory:

```powershell
cd frontend/flutter_app
```

Install dependencies:

```powershell
flutter pub get
```

Run the application in Chrome:

```powershell
flutter run -d chrome
```

Analyze the project:

```powershell
flutter analyze
```

Build the web application:

```powershell
flutter build web --release
```

## 6. Deployment

- **Frontend:** GitHub Pages
- **Backend:** Render
- **Authentication:** Supabase Google OAuth
- **Research History:** Supabase

Frontend deployment:

https://deepasri-thinkzons.github.io/web-research-ai-agent/

Backend deployment:

https://web-research-ai-agent-api.onrender.com

## 7. Security Notes

- Never commit Google OAuth client secrets.
- Never commit Supabase private or secret keys.
- Keep local environment files out of version control.
- Configure authorized redirect URLs correctly.
- Use HTTPS for production authentication and API communication.

## 8. Project Goal

Researchly aims to combine AI-powered web research, structured reporting, user authentication, and an interactive research experience into one accessible application.

**Research. Verify. Understand. Discover.**