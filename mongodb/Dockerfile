FROM mongodb/mongodb-community-server@sha256:0f2896e7e6bc81b458b5777ff5bcdc8d0bd7f50bcc3ba6c4b77b9d7335d8f21b
COPY --chown=mongodb:mongodb ./nosqlfiles/bdd.js /docker-entrypoint-initdb.d/
EXPOSE 27017

