MYSQL_VERSION = 8.0.33
POSTGRESQL_VERSION = 10.14
MONGODB_VERSION = 100.4.0

all: mysql-$(MYSQL_VERSION)-layer.zip mariadb-layer.zip postgresql-$(POSTGRESQL_VERSION)-layer.zip mongodb-tools-$(MONGODB_VERSION)-layer.zip

mysql: mysql-$(MYSQL_VERSION)-layer.zip
mysql-arm64: mysql-$(MYSQL_VERSION)-layer-arm64.zip
mariadb: mariadb-layer.zip
postgresql: postgresql-$(POSTGRESQL_VERSION)-layer.zip
mongodb: mongodb-tools-$(MONGODB_VERSION)-layer.zip

mysql-$(MYSQL_VERSION)-layer.zip:
	docker build --platform linux/amd64 -f Dockerfile.mysql . -t mysql-layer --build-arg VERSION=$(MYSQL_VERSION)
	docker container cp $(shell docker container create mysql-layer):/root/mysql-$(MYSQL_VERSION)-layer.zip .

# arm64 build for the native-arm64 PHP image (PdfFidelityAiTest path on
# asknicelydo). The Dockerfile rebuilds mysqldump from source so the output
# binary is arch-native — only the platform flag changes from the amd64 build.
#
# Note: `docker container create` runs as part of the cp recipe line (not in
# a Make-time $(shell ...) like the amd64 target above) so it's guaranteed to
# run AFTER docker build finishes. The amd64 target's $(shell ...) pattern
# can race when the image is built and the container create runs in the same
# Make evaluation — see README "Known issues".
mysql-$(MYSQL_VERSION)-layer-arm64.zip:
	docker build --platform linux/arm64 -f Dockerfile.mysql . -t mysql-layer-arm64 --build-arg VERSION=$(MYSQL_VERSION)
	CID=$$(docker container create mysql-layer-arm64) && \
	docker container cp $$CID:/root/mysql-$(MYSQL_VERSION)-layer.zip ./mysql-$(MYSQL_VERSION)-layer-arm64.zip && \
	docker container rm $$CID

mariadb-layer.zip:
	docker build --platform linux/amd64 -f Dockerfile.mariadb . -t mariadb-layer
	docker container cp $(shell docker container create mariadb-layer):/root/mariadb-layer.zip .

postgresql-$(POSTGRESQL_VERSION)-layer.zip:
	docker build --platform linux/amd64 -f Dockerfile.postgresql . -t postgresql-layer --build-arg VERSION=$(POSTGRESQL_VERSION)
	docker container cp $(shell docker container create postgresql-layer):/root/postgresql-$(POSTGRESQL_VERSION)-layer.zip .

mongodb-tools-$(MONGODB_VERSION)-layer.zip:
	docker build --platform linux/amd64 -f Dockerfile.mongodb . -t mongodb-layer --build-arg VERSION=$(MONGODB_VERSION)
	docker container cp $(shell docker container create mongodb-layer):/root/mongodb-tools-$(MONGODB_VERSION)-layer.zip .

clean:
	rm -f *.zip
