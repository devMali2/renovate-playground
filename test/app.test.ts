import request from 'supertest';
import { createApp } from '../src/app';

describe('renovate-playground API', () => {
  const app = createApp();

  it('GET /health returns ok', async () => {
    const res = await request(app).get('/health');
    expect(res.status).toBe(200);
    expect(res.body.status).toBe('ok');
  });

  it('GET /users returns users sorted by name', async () => {
    const res = await request(app).get('/users');
    expect(res.status).toBe(200);
    expect(res.body.map((u: { name: string }) => u.name)).toEqual(['Asha', 'Meera', 'Ravi']);
  });

  it('GET /users/by-team groups users', async () => {
    const res = await request(app).get('/users/by-team');
    expect(res.status).toBe(200);
    expect(res.body.billing).toHaveLength(2);
  });
});
