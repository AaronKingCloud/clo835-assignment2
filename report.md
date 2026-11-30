# CLO835 Assignment 2 — report

| | |
|---|---|
| Name | Aaron King |
| Student ID | 040171092 |
| Language chosen | Python |
| Docker Hub image | `aaronkingtech/clo835-assignment2` |
| Your repository | `https://github.com/AaronKingCloud/clo835-assignment2` |

## 1. The pipeline

The workflow in `.github/workflows/docker.yml` runs on every push to `main` or `master`. On an `ubuntu-latest` runner it checks out the code, sets up Docker Buildx, logs in to Docker Hub, then builds the image for `linux/amd64` and pushes it with two tags: the version (`0.2`, then `0.3`) and the commit SHA. The version is set in one `VERSION` variable, which I changed from `0.2` to `0.3` for the second release so the 0.2 image was never overwritten. The login uses two repository secrets, `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN`, so no credentials are in the file. The token is scoped to Read & Write with a 30-day expiry.

## 2. The problems that you met

1. **Wrong path to the starter files.** `cp -R ../CLO835_Fall_2026/assignment-2/. .` failed with `cp: cannot stat ... No such file or directory`. The command assumed the course repo was cloned as `CLO835_Fall_2026`, but on my VM I had cloned it as `~/course-src`. I fixed it with the real path: `cp -R ~/course-src/assignment-2/. .`
2. **`services.yaml` instead of `service.yaml`.** When saving my finished Service in nano, it was saved as `services.yaml`, and `ls k8s/` showed the starter `service.yaml` with the TODOs was still there. `kubectl apply -f service.yaml` would have applied the TODO template and failed. I fixed it with `git mv -f k8s/services.yaml k8s/service.yaml`, committed, pushed and pulled on the master, and confirmed with `ls k8s/` before running `kubectl apply`.
3. **The starter Dockerfile's `COPY . .`.** The Dockerfile is at the repo root, so the build context is the whole repository, and the generic `COPY . .` would copy `.github`, `k8s`, `report.md` and all six language folders into the image. There is no `.dockerignore` to filter them out. That means a bigger image, files that don't belong in production, and cache rebuilds whenever an unrelated file changes. I changed it to `COPY apps/python/ .` so the image holds only the app (41.25 MB on Docker Hub).

## 3. The rollout

Output after releasing version 0.3:

```
$ kubectl rollout history deployment/clo835-app
deployment.apps/clo835-app
REVISION  CHANGE-CAUSE
1         v0.2 initial deploy
2         v0.3 add student ID

$ kubectl get rs
NAME                    DESIRED   CURRENT   READY   AGE
clo835-app-5d9b485bc8   0         0         0       37m
clo835-app-9b95499d7    3         3         3       3m33s

$ kubectl get pods -o wide
NAME                          READY   STATUS    RESTARTS   AGE     IP           NODE          NOMINATED NODE   READINESS GATES
clo835-app-9b95499d7-6htxj    1/1     Running   0          7m8s    10.244.2.4   workernode2   <none>           <none>
clo835-app-9b95499d7-8rb6p    1/1     Running   0          7m12s   10.244.2.3   workernode2   <none>           <none>
clo835-app-9b95499d7-cq76t    1/1     Running   0          7m10s   10.244.1.4   workernode1   <none>           <none>
```

## 4. The rollback

Before `kubectl rollout undo`, ReplicaSet `clo835-app-9b95499d7` (0.3) held all 3 Pods and `clo835-app-5d9b485bc8` (0.2) held 0. After the undo they swapped: `clo835-app-5d9b485bc8` holds 3 and `clo835-app-9b95499d7` holds 0. No new image or ReplicaSet was needed. The 0.2 image was never overwritten on Docker Hub, and the old ReplicaSet still held the 0.2 Pod template, so the rollback just scaled it back up to 3. Kubernetes stores which image to run, not the image itself, so rolling back changes a reference, not the code.

```
$ kubectl get rs
NAME                    DESIRED   CURRENT   READY   AGE
clo835-app-5d9b485bc8   3         3         3       59m
clo835-app-9b95499d7    0         0         0       25m
```

## 5. Proof

| Version | Address | Screenshot |
|---|---|---|
| 0.2 | `http://100.53.61.133:30000` | ![v0.2](screenshots/v02-browser.png) |
| 0.3 | `http://100.53.61.133:30000` | ![v0.3](screenshots/v03-browser.png) |

The full report, with all screenshots and explanations, is submitted on Blackboard.
