Lafon Romain, B3 ASRBD

## TP Virtualisation & Docker

Création du réseau docker dedié :

```bash
romain@Romain:~/tp-docker-virtualisation$ docker network create rzo-doc
ac9f74526a5c310bd071dbdf13791bb44ec98a42628b30589feb34acc2e05943
```

Lancement de Mysql avec des définition des mot de passe administrateur et du compte user.

```bash
romain@Romain:~/tp-docker-virtualisation$ docker run -d \
  --name mysql \
  --network rzo-doc \
  -v mysql-data:/var/lib/mysql \
  -e MYSQL_ROOT_PASSWORD=******** \
  -e MYSQL_DATABASE=wordpress \
  -e MYSQL_USER=wpuser \
  -e MYSQL_PASSWORD=******** \
  mysql:8.4
```

Lancement de wordpress depuis le port 3000:80

```bash
romain@Romain:~/tp-docker-virtualisation$ docker run -d \
  --name wordpress \
  --network rzo-doc \
  -p 3000:80 \
  -v wp-data:/var/www/html \
  -e WORDPRESS_DB_HOST=mysql \
  -e WORDPRESS_DB_USER=wpuser \
  -e WORDPRESS_DB_PASSWORD=******** \
  -e WORDPRESS_DB_NAME=wordpress \
  wordpress:latest
```

Création d'un article Wordpress

Article "TP Docker romain LAFON" publié le 16 décembre 2026, visible sur http://localhost:3000. La liste des articles contient "TP Docker romain LAFON" et "Bonjour tout le monde !".

Suppressions des conteneurs :

```bash
romain@Romain:~/tp-docker-virtualisation$ docker stop wordpress mysql
romain@Romain:~/tp-docker-virtualisation$ docker rm wordpress mysql
romain@Romain:~/tp-docker-virtualisation$ docker ps -a
romain@Romain:~/tp-docker-virtualisation$ docker volume ls
```

Relance du conteneur de la base de donnée mysql :

```bash
romain@Romain:~/tp-docker-virtualisation$ docker run -d --name mysql --network rzo-doc \
  -v mysql-data:/var/lib/mysql \
  -e MYSQL_ROOT_PASSWORD=******** \
  -e MYSQL_DATABASE=wordpress \
  -e MYSQL_USER=wpuser \
  -e MYSQL_PASSWORD=******** \
  mysql:8.4
```

Relance du word press avec le réseau docker :

```bash
romain@Romain:~/tp-docker-virtualisation$ docker run -d --name wordpress --network rzo-doc -p 3000:80 \
  -v wp-data:/var/www/html \
  -e WORDPRESS_DB_HOST=mysql \
  -e WORDPRESS_DB_USER=wpuser \
  -e WORDPRESS_DB_PASSWORD=******** \
  -e WORDPRESS_DB_NAME=wordpress \
  wordpress:latest
```

Vérification de l'article, on s'aperçoit qu'il est toujours présent malgré la suppréssion des conteneurs :

La liste des articles contient toujours "TP Docker romain LAFON".

Création du fichier .env avec les mots de passes :

```bash
romain@Romain:~/tp-docker-virtualisation$ cd ~/tp-docker-virtualisation
romain@Romain:~/tp-docker-virtualisation$ nano .env
romain@Romain:~/tp-docker-virtualisation$ ls
README.md
romain@Romain:~/tp-docker-virtualisation$ ls -a
.  ..  .env  .git  README.md
```

J'avais oublié que le .env était caché et qu'il fallait mettre un -a pour voir les fichiers de sous systèmes.

Dockerfile basé sur l'image WordPress, avec un health check qui vérifie que le serveur web du conteneur répond.

```dockerfile
FROM wordpress:latest
HEALTHCHECK CMD curl -f http://localhost/
```

Relance de WordPress avec mon image wordpress-tp, maintenant on appel le .env pour les mots de passes admin et user ex $DB_PASSWORD au lieu de mettre le mot de passe dans la commande :

```bash
romain@Romain:~/tp-docker-virtualisation$ docker rm -f wordpress
romain@Romain:~/tp-docker-virtualisation$ source .env
romain@Romain:~/tp-docker-virtualisation$ docker run -d --name wordpress --network rzo-doc -p 3000:80 \
  -v wp-data:/var/www/html \
  -e WORDPRESS_DB_HOST=mysql -e WORDPRESS_DB_USER=wpuser \
  -e WORDPRESS_DB_PASSWORD=$DB_PASSWORD -e WORDPRESS_DB_NAME=wordpress \
  wordpress-tp
```

Ajout d'un restart policy :

```bash
romain@Romain:~/tp-docker-virtualisation$ docker update --restart unless-stopped wordpress
wordpress
```

Limite de ressource mémoire de 512mo à Wordpress :

```bash
romain@Romain:~/tp-docker-virtualisation$ docker update --memory=512m wordpress
wordpress
```

Inspection du réseau :

```bash
romain@Romain:~/tp-docker-virtualisation$ docker network inspect rzo-doc
```

```text
"Name": "rzo-doc",
"Driver": "bridge",
"Subnet": "172.19.0.0/16",
"Gateway": "172.19.0.1",
"Containers": {
    "Name": "mysql",      "IPv4Address": "172.19.0.2/16"
    "Name": "wordpress",  "IPv4Address": "172.19.0.3/16"
}
```

Docker-compose.yml :

```yaml
services:
  mysql:
    image: mysql:8.4
    restart: unless-stopped
    environment:
      MYSQL_ROOT_PASSWORD: ${DB_ROOT_PASSWORD}
      MYSQL_DATABASE: wordpress
      MYSQL_USER: wpuser
      MYSQL_PASSWORD: ${DB_PASSWORD}
    volumes:
      - mysql-data:/var/lib/mysql

  wordpress:
    build: .
    restart: unless-stopped
    mem_limit: 512m
    ports:
      - "3000:80"
    environment:
      WORDPRESS_DB_HOST: mysql
      WORDPRESS_DB_USER: wpuser
      WORDPRESS_DB_PASSWORD: ${DB_PASSWORD}
      WORDPRESS_DB_NAME: wordpress
    volumes:
      - wp-data:/var/www/html

  phpmyadmin:
    image: phpmyadmin
    ports:
      - "8081:80"
    environment:
      PMA_HOST: mysql

volumes:
  mysql-data:
    name: mysql-data
  wp-data:
    name: wp-data

networks:
  default:
    name: rzo-doc
```

Ajout de phpMyAdmin sur le port 8081

```yaml
  phpmyadmin:
    image: phpmyadmin
    ports:
      - "8081:80"
    environment:
      PMA_HOST: mysql
```

Lancement des conteneurs :

```bash
romain@Romain:~/tp-docker-virtualisation$ docker compose up -d
 Network rzo-doc                                   Created
 Container tp-docker-virtualisation-wordpress-1    Started
 Container tp-docker-virtualisation-mysql-1        Started
 Container tp-docker-virtualisation-phpmyadmin-1   Started
```

Test phpmyadmin sur le port 8081 :

Page de connexion sur http://localhost:8081, utilisateur wpuser. Une fois connecté : serveur mysql, MySQL 8.4.13, base wordpress visible.

```bash
romain@Romain:~/tp-docker-virtualisation$ docker compose ps
SERVICE      STATUS                    PORTS
mysql        Up 13 minutes             3306/tcp, 33060/tcp
phpmyadmin   Up 13 minutes             0.0.0.0:8081->80/tcp
wordpress    Up 13 minutes (healthy)   0.0.0.0:3000->80/tcp
```

La connexion est bien réussi avec l'administrateur sur la bdd.

MySQL n'a aucun port publié sur l'hôte : 3306/tcp donc sans redirection, contrairement à WordPress et phpMyAdmin.

Arrêt de docker :

```bash
romain@Romain:~/tp-docker-virtualisation$ docker compose down
 Container tp-docker-virtualisation-mysql-1        Removed
 Container tp-docker-virtualisation-phpmyadmin-1   Removed
 Container tp-docker-virtualisation-wordpress-1    Removed
 Network rzo-doc                                   Removed
```

## Difficultés rencontrées

**docker introuvable dans Ubuntu** : Docker Desktop n'était pas relié à Ubuntu. J'ai activé Ubuntu dans Settings → Resources → WSL Integration.

```bash
romain@Romain:~$ docker run hello-world
The command 'docker' could not be found in this WSL 2 distro.
We recommend to activate the WSL integration in Docker Desktop settings.
```

**permission denied sur docker.sock** : mon utilisateur n'avait pas le droit d'utiliser Docker. J'ai ajouté mon utilisateur au groupe docker, puis redémarré WSL.

```bash
romain@Romain:~$ docker run hello-world
permission denied while trying to connect to the docker API at unix:///var/run/docker.sock
romain@Romain:~$ sudo usermod -aG docker $USER
```

**wsl --shutdown introuvable** : j'avais tapé la commande dans Ubuntu alors qu'elle se tape dans PowerShell.

```bash
romain@Romain:~$ wsl --shutdown
Command 'wsl' not found, but can be installed with:
sudo apt install wsl
```

**.env invisible avec ls** : c'est un fichier caché, il faut faire `ls -a` pour le voir.

**docker-compose.yml enregistré avec un mauvais nom** : j'avais gardé `nano` dans le nom du fichier. Nano m'a demandé "Save file under DIFFERENT NAME?", j'ai répondu `Y` après avoir supprimé `nano` pour garder `docker-compose.yml`.

