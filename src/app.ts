import express from 'express';
import _ from 'lodash';

export interface User {
  id: number;
  name: string;
  team: string;
}

const users: User[] = [
  { id: 1, name: 'Asha', team: 'billing' },
  { id: 2, name: 'Ravi', team: 'customer' },
  { id: 3, name: 'Meera', team: 'billing' },
];

export function createApp() {
  const app = express();
  app.use(express.json());

  app.get('/health', (_req, res) => {
    res.json({ status: 'ok', service: process.env.SERVICE_NAME ?? 'renovate-playground' });
  });

  app.get('/users', (_req, res) => {
    res.json(_.sortBy(users, 'name'));
  });

  app.get('/users/by-team', (_req, res) => {
    res.json(_.groupBy(users, 'team'));
  });

  return app;
}
