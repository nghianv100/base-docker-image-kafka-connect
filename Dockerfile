FROM cd.artifactory.aus.thenational.com/rhel9:latest

ARG HTTP_PROXY
ARG NO_PROXY
ARG ARTIFACTORY_USERPASS

ENV COMPONENT=kafka-connect \
    CONFLUENT_VERSION="7.7" \
    VAULT_VERSION="1.17.7+ent" \
    APPD_VERSION="24.2.0.35552" \
    KAFKA_UTILS_VERSION="0.1.0" \
    RUBY_VERSION="3.3.2" \
    RUBY_MINOR_VERSION+"3.3" \
    PYTHON_VERSION="3.11"

LABEL maintainer="TLM.Support@nab.com.au" \
      vendor="Confluent" \
      summary="The Kafka Connect Base image contains Kafka Connect and all of its dependencies"

ENV APP_HOME=/opt/app \
    LOGS_PATH=/opt/logs \
    APP_PATH=/opt/apm \
    PY_SITE_PACKAGES_32=/usr/local/lib/python${PYTHON_VERSION}/site-packages \
    PY_SITE_PACKAGES_64=/usr/local/lib64/python${PYTHON_VERSION}/site-packages \
    CONFLUENT_JAVA_COMMON_LOCATION=/usr/share/java/confluent-common \
    CONFLUENT_DOCKER_UTILS_LOCATION=/opt/app/conf/confluent/docker_utils

ENV APP_CONF=${APP_HOME}/conf \
    SE_LIB=${APP_HOME}/lib \
    SE_BIN=${APP_HOME}/bin \
    CONF_UTIL_32=${PY_SITE_PACKAGES_32}/confluent/docker_utils \
    CONF_UTIL_64=${PY_SITE_PACKAGES_64}/confluent/docker_utils
ENV TMP_UTIL=${SE_LIB}/confluent/docker_utils \
    STARTUP_SCRIPT=${SE_BIN}/app-startup.sh \
    DEPLOY_CONNECTOR_PLUGINS=${SE_BIN}/deploy_connector_plugins.sh \
    CONNECTOR_PLUGINS=${APP_CONF}/connectors.txt

ENV ARTIFACTORY_HOST=artifactory.aus.thenational.com
ENV ARTIFACTORY=https://${ARTIFACTORY_HOST}/artifactory \
    AWS_RDS_CA_BUNDLE_URI=ESE-build/com/nab/ca-bundles/aws/rds \
    AWS_RDS_CA_BUNDLE=rds-ca-rsa2048-g1.pem \
    APPD_URI=ESE-build/com/apm/Appdynamics-AppServerAgent \
    KAFKA_UTILS_URI=TLM-MAVEN-build/au/com/nab/tlm/lib-kafka-connect-utils \
    VAULT_URI=hashicorp-remote-cache/vault \
    RUBY_URI=ruby-pub-cache \
    APPD_PACKAGE=Appdynamics-AppServerAgent-${APPD_VERSION}.tar.gz \
    VAULT_PACKAGE=vault.zip \
    KAFKA_UTILS_PACKAGE=lib-kafka-connect-utils-${KAFKA_UTILS_VERSION}.zip \
    RUBY_PACKAGE=ruby-${RUBY_VERSION}.tar.xz

ENV FLUENTD_PATH=/fluentd/vendor/bundle/ruby/${RUBY_VERSION}
ENV PATH=${FLUENTD_PATH}/bin:${PATH} \
    GEM_PATH=${FLUENTD_PATH} \
    GEM_HOME=${FLUENTD_PATH}

ENV FLUENTD_OPT="--log /opt/logs/fluentd.log --log-rorate-size 1000000" \
    FLUENTD_CONF=fluentd.conf \
    FLUENTD_PID=${APP_CONF}/${COMPONENT}/fluentd \
    FLUENTD_DISABLE_BUNDLER_INJECTION=1

ENV http_proxy=${HTTP_PROXY} \
    https_proxy=${HTTP_PROXY} \
    no_proxy=${NO_PROXY} \
    PIP_INDEX_URL=${ARTIFACTORY}/api/pypi/nab-python/simple \
    PIP_CERT="/usr/share/pki/ca-trust-source/anchors/NAB Internal Root CA.crt"

RUN mkdir -p ${APP_HOME} ${LOGS_PATH} ${LOGS_PATH}/consolelogs ${APM_PATH} ${APP_CONF} ${SE_LIB} ${SE_BIN} ${TMP_UTIL} ${CONFLUENT_JAVA_COMMON_LOCATION} ${CONFLUENT_DOCKER_UTILS_LOCATION} ${CONF_UTIL_32} ${CONF_UTIL_64}
RUN mkdir -p ${APP_CONF}/${COMPONENT} ${APP_CONF}/${COMPONENT}/secrets ${APP_CONF}/${COMPONENT}/jars ${APP_CONF}/schema-registry

RUN ln -sf /usr/share/zoneinfo/Australia/Melbourne /etc/localtime

COPY yum /etc/yum.repos.d/

RUN update-ca-trust extract
RUN rpm --import ${ARTIFACTORY}/confluent-remote/rpm/${CONFLUENT_VERSION}/archive.key

RUN yum upgrade -y \
    && yum install -y bc jq initscripts libaio libtool unzip zip xz git make autoconf automake bison patch readline readline-devel openssl openssl-devel wget gcc gcc-c++ glibc-common zlib zlib-devel bzip2 bzip2-devel libffi-devel sqlite-devel pcre-devel java-17-openjdk python${PYTHON_VERSION} python${PYTHON_VERSION}-devel python${PYTHON_VERSION}-pip

