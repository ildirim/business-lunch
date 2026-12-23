# Admin dashboard

React 19, TypeScript, Vite, Ant Design, React Router, TanStack Query, Axios, React Hook Form, Zod.

```bash
npm ci
npm run dev        # http://localhost:5173, needs the backend on port 3000
npm run lint && npm test && npm run build
```

`API_PROXY_TARGET` in `.env.local` points the development server at another backend. In production nginx
serves the build and forwards `/api`, so the dashboard has no build-time settings.

| Folder | Contents |
| --- | --- |
| `src/app` | Frame, menu and routes. Both come from `navigation.tsx` |
| `src/auth` | Session and login |
| `src/components` | `ResourceTable` for paged lists, `FormModal` for forms, `ActionButton` for confirmed actions |
| `src/lib` | API client, types, money, form schemas |
| `src/pages` | One file per page |

The menu shows what the administrator's permissions allow. The API enforces them.
