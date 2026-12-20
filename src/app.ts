import express from 'express';
import _ from 'lodash';
import dayjs from 'dayjs';
import { z } from 'zod';

export interface User {
  id: number;
  name: string;
  team: string;
}

const newUserSchema = z.object({
  name: z.string().min(1),
  team: z.string().min(1),
});

const users: User[] = [
  { id: 1, name: 'Asha', team: 'billing' },
  { id: 2, name: 'Ravi', team: 'customer' },
  { id: 3, name: 'Meera', team: 'billing' },
];

export function createApp() {
  const app = express();
  app.use(express.json());

  app.get('/health', (_req, res) => {
    res.json({
      status: 'ok',
      service: process.env.SERVICE_NAME ?? 'renovate-playground',
      time: dayjs().toISOString(),
    });
  });

  app.get('/users', (_req, res) => {
    res.json(_.sortBy(users, 'name'));
  });

  app.get('/users/by-team', (_req, res) => {
    res.json(_.groupBy(users, 'team'));
  });

  app.post('/users', (req, res) => {
    const parsed = newUserSchema.safeParse(req.body);
    if (!parsed.success) {
      res.status(400).json({ error: 'Invalid user', issues: parsed.error.issues.length });
      return;
    }
    const user: User = { id: users.length + 1, ...parsed.data };
    users.push(user);
    res.status(201).json(user);
  });

  return app;
}
