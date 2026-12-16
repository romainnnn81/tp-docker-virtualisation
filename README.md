# tp-docker-virtualisation
#TP 1 docker et virtualisation

#Création du réseau docker dedié :
romain@Romain:~/tp-docker-virtualisation$ docker network create rzo-doc
ac9f74526a5c310bd071dbdf13791bb44ec98a42628b30589feb34acc2e05943

#Lancement de Mysql avec des définition des mot de passe administrateur et du compte user.
romain@Romain:~/tp-docker-virtualisation$ docker run -d \
  --name mysql \
  --network rzo-doc \
  -v mysql-data:/var/lib/mysql \
  -e MYSQL_ROOT_PASSWORD=Mdpadmin \
  -e MYSQL_DATABASE=wordpress \
  -e MYSQL_USER=wpuser \
  -e MYSQL_PASSWORD=Mdpuser \
  mysql:8.4
Unable to find image 'mysql:8.4' locally
8.4: Pulling from library/mysql
79bd3270d327: Pull complete
6f8a7541e1c6: Pull complete
03d72ba1513a: Pull complete
5732e5d6f134: Pull complete
d0a06b14467a: Pull complete
e44a902851f9: Pull complete
54c9de00c3e5: Pull complete
4eb041f1c0c8: Pull complete
2e0bef96c96e: Pull complete
9994b4c57ac5: Pull complete
0ac4eec43f03: Download complete
408ebbc0af28: Download complete
Digest: sha256:2eefa37102820b382a2655dd5f0d3c237dc9e7101881cf8606f0552b134676ac
Status: Downloaded newer image for mysql:8.4
616b3bdbe505c1f6bcb8b9d6320fdc6d525190618f08696f8d2ff824190de8b8

#Lancement de wordpress depuis le port 3000:80 
romain@Romain:~/tp-docker-virtualisation$ docker run -d \
  --name wordpress \
  --network rzo-doc \
  -p 3000:80 \
  -v wp-data:/var/www/html \
  -e WORDPRESS_DB_HOST=mysql \
  -e WORDPRESS_DB_USER=wpuser \
  -e WORDPRESS_DB_PASSWORD=Mdpuser \
  -e WORDPRESS_DB_NAME=wordpress \
  wordpress:latest
Unable to find image 'wordpress:latest' locally
latest: Pulling from library/wordpress
22344644b4f4: Pull complete
6ee10ec02b88: Pull complete
3264d1260c98: Pull complete
fe5927cf3c0e: Pull complete
9859618750bc: Pull complete
35411c830480: Pull complete
ad359aaffe12: Pull complete
64ec0a597d17: Pull complete
528ad6dc63cf: Pull complete
13b6aefba1d7: Pull complete
d2a360d2831d: Pull complete
4f4fb700ef54: Pull complete
994be2e62c55: Pull complete
16fee171d74e: Pull complete
993cd8853697: Pull complete
0c8a0b0ef32a: Pull complete
4952f919eb08: Pull complete
9bfc9cc2d89a: Pull complete
09c75a811232: Pull complete
e0d96acd5029: Pull complete
7984e164f958: Pull complete
c9a1d87fc009: Pull complete
747e743ad987: Pull complete
40748add9f4f: Pull complete
174011f5b0bd: Download complete
a2b37e433634: Download complete
Digest: sha256:4970ecc8fd82e1372e52efe925e438ab9dbe53059778a1607954802c07cf4b5b
Status: Downloaded newer image for wordpress:latest
964c631263501f4432e1bc6f70dfdc36996e449534d3e425e29c526a6562e553

#Relance du word press avec le réseau docker :
romain@Romain:~/tp-docker-virtualisation$ docker run -d --name wordpress --network rzo-doc -p 3000:80 \
  -v wp-data:/var/www/html \
  -e WORDPRESS_DB_HOST=mysql \
  -e WORDPRESS_DB_USER=wpuser \
  -e WORDPRESS_DB_PASSWORD=Mdpuser \
  -e WORDPRESS_DB_NAME=wordpress \
  wordpress:latest
e13d5492fb9040ee8b385dd17e19b69468552aef2f938686c0452e89397af9f2

#Création du fichier .env avec les mots de passes :
romain@Romain:~/tp-docker-virtualisation$ cd ~/tp-docker-virtualisation
romain@Romain:~/tp-docker-virtualisation$ ls
README.md
romain@Romain:~/tp-docker-virtualisation$ nano .env
romain@Romain:~/tp-docker-virtualisation$ ls
README.md
romain@Romain:~/tp-docker-virtualisation$ ls -a
.  ..  .env  .git  README.md
#J’avais oublié que le .env était caché et qu’il fallait mettre un -a  pour voir les fichiers de sous systèmes.
