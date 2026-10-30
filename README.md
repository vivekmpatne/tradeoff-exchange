# Tradeoff Exchange

Start implementing TRADEOFF using the master specification in the attached document. Complete Phase 1 (foundation and authentication) with full backend database integration:

1. Brand identity and UI foundation: Clean white/light background, coral/orange accent, dark navy typography, soft grey surfaces, responsive layouts with navbar, authenticated header, and footer.
2. Database and backend setup: Profiles schema linked to authentication users (email, full name, headline, bio, avatar, to_credits initialized to 5 welcome credits, role, rating stats).
3. Authentication flow: Sign up (/register) and login (/login) with real credentials validation, automatic profile creation, and wallet initialization.
4. Session management and protected route guards: Persistent auth context, route protection for authenticated areas, header user menu with credit badge and sign out.
5. Testing and verification: Ensure registration, login, session retention, and protected route redirection work properly with zero mock data.

This project was built with [Lovable](https://lovable.dev).

## Build with Lovable

Continue developing this project in the [Lovable editor](https://lovable.dev/projects/63b06b4b-36b0-4348-91b9-96de3517868b).

- **Ship faster**: describe what you want to build and Lovable handles the code.
- **Stay in sync**: every change made in Lovable is committed straight to this repository.
- **Full ownership**: this code is yours. Push to `main` on GitHub and your changes sync back into Lovable, ready for your next prompt.

## Development

Prefer working locally? You need Node.js and npm — [install with nvm](https://github.com/nvm-sh/nvm#installing-and-updating).

```sh
git clone <this-repository-url>
cd <repository-name>
npm i
npm run dev
```
