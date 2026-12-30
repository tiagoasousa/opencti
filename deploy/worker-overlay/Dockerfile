ARG BASE_IMAGE=opencti/worker:7.261224.0
FROM ${BASE_IMAGE}
# Local OpenCTI patch overlay (fork tiagoasousa/opencti, branch patches/7.261224).
# P1: non-blocking Work expectation report.
COPY pycti/api/opencti_api_work.py /usr/local/lib/python3.12/site-packages/pycti/api/opencti_api_work.py
# P2: WORKER_INCLUDED_QUEUES / WORKER_EXCLUDED_QUEUES affinity filter.
COPY worker/worker.py /opt/opencti-worker/worker.py
