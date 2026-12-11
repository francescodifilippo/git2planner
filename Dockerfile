FROM python:3.12-slim@sha256:5b5fe805d367f8f5a359ded6ab2652b7f9a206453ee6ee789c0045ba6ec15016 AS build
WORKDIR /src
COPY pyproject.toml README.md LICENSE CHANGELOG.md ./
COPY src ./src
COPY constraints-release.txt ./
ENV PIP_CONSTRAINT=/src/constraints-release.txt
ENV PIP_BUILD_CONSTRAINT=/src/constraints-release.txt
RUN pip install --no-cache-dir build && python -m build --wheel --outdir /dist

FROM python:3.12-slim@sha256:5b5fe805d367f8f5a359ded6ab2652b7f9a206453ee6ee789c0045ba6ec15016
LABEL org.opencontainers.image.title="git2planner" \
      org.opencontainers.image.description="Sync Git issues with Microsoft Planner tasks" \
      org.opencontainers.image.source="https://github.com/francescodifilippo/git2planner" \
      org.opencontainers.image.licenses="MIT"
COPY --from=build /dist/*.whl /tmp/
COPY constraints-release.txt /tmp/constraints-release.txt
RUN pip install --no-cache-dir -c /tmp/constraints-release.txt /tmp/*.whl && rm /tmp/*.whl \
    && useradd --create-home --uid 10001 git2planner
USER git2planner
WORKDIR /work
ENTRYPOINT ["git2planner"]
CMD ["sync"]
