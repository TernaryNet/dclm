# Docker commands

## Delete all containers
> docker container prune

## Delete all images
> docker system prune -a

## Additional Terminals
Use docker exec to connect a new terminal to a running container:

  docker exec -it <container_name_or_id> /bin/bash

  Steps:

  1. Find running containers:
  docker ps

  2. Connect to container:
  docker exec -it container_name /bin/bash

  Examples:
  ### Using container name
  docker exec -it my_container /bin/bash

  ### Using container ID
  docker exec -it abc123def456 /bin/bash

  ### If bash isn't available, try sh
  docker exec -it container_name /bin/sh

  ### Run specific commands
  docker exec -it container_name python --version
  docker exec -it container_name ls -la

  Flags:
  - -i = interactive
  - -t = allocate pseudo-TTY (terminal)

  This creates a new shell session in the existing running container without affecting the main process.


# To use a docker-compose.yml file:

Basic commands:
## Start services (builds if needed)
**docker-compose up**

## Start in background (detached)
**docker-compose up -d**

## Stop services
**docker-compose down**

## Build/rebuild images
**docker-compose build**

## View logs
**docker-compose logs**

## View running services
**docker-compose ps**

### Example docker-compose.yml:
```yaml
version: '3.8'
services:
  app:
    build: .
    ports:
      - "8080:80"
    volumes:
      - ./data:/app/data
    environment:
      - ENV_VAR=value
    deploy:
      resources:
        reservations:
          devices:
            - driver: nvidia
              count: all
              capabilities: [gpu]
```

## Common workflow:
1. Create docker-compose.yml in your project directory
2. Run **docker-compose up** to start
3. Run **docker-compose down** to stop
4. Run **docker-compose up -d** for background mode

Other useful commands:
## Restart specific service
**docker-compose restart app**

## Execute command in running container
**docker-compose exec app bash**

## Scale services
**docker-compose up --scale app=3**
