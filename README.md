# Load Balancer Lab

Three copies of a small Python service behind an nginx reverse proxy, with HTTPS, an HTTP to HTTPS redirect, rate limiting and automatic failover. Runs locally with Docker Compose.

The app image comes from my [CI/CD pipeline project](https://github.com/jainilpatelwork-lgtm/cicd-pipeline) (published to GitHub Container Registry).

## What it does

- **Round-robin load balancing** across `app1`, `app2` and `app3`. A shared upstream zone keeps the rotation consistent across nginx worker processes.
- **Failover**: if a server stops answering, nginx retries the request on another one and temporarily takes the dead server out of rotation (`max_fails` and `fail_timeout`).
- **HTTPS** with a self-signed certificate; plain HTTP redirects to HTTPS.
- **Rate limiting** per client IP (10 requests/second, burst of 20).
- Each replica reports its own name at `/version`, so you can see which one answered.

## Run it

    ./make-certs.sh
    docker compose up -d

Ports are bound to localhost only: HTTP on 8080, HTTPS on 8443.

## Try it

Watch the rotation:

    for i in 1 2 3 4 5 6; do curl -sk https://localhost:8443/version; echo; done

Test failover by stopping one server. Requests keep succeeding and are answered by the others:

    docker compose stop app2
    for i in 1 2 3 4 5 6; do curl -sk -w " [%{http_code}]\n" https://localhost:8443/version; done
    docker compose start app2

## Notes

- The certificate is self-signed, so `curl` needs `-k` and browsers show a warning.
- Failure detection is passive: the first request after a server dies can be briefly delayed while nginx retries.

## Stack

nginx · Docker Compose · Python · TLS · GitHub Container Registry
