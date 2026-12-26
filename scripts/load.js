import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
  vus: 10,
  duration: '60s',
  thresholds: { http_req_failed: ['rate==0'] },
};

export default function () {
  const res = http.post('http://nginx/orders', JSON.stringify({ item: 'load', amount: 10 }), {
    headers: { 'Content-Type': 'application/json' },
  });
  check(res, { 'status is 201': (r) => r.status === 201 });
  sleep(0.5);
}
