# klab — ซิมมูเลเตอร์ฝึกสอบ CKA บนเครื่องตัวเอง

ซิมมูเลเตอร์สอบ CKA ที่รันบนเครื่องของคุณเอง:
โจทย์ 30 ข้อใน 2 ชุด (cka-a 17 ข้อ, cka-b 13 ข้อ) ครบทุก domain บนคลัสเตอร์ Kubernetes 2 ตัว (v1.37 เทียบเท่าข้อสอบจริง),
จับเวลา 120 นาที, ตรวจคะแนนอัตโนมัติราย sub-task พร้อมเฉลยละเอียด — ทำงานบน
kind + Docker (WSL2)

สอดคล้องกับ CKA curriculum ปัจจุบัน (v1.37, competencies ฉบับหลัง ก.พ. 2025):
Troubleshooting, Cluster Architecture/Installation/Configuration,
Services & Networking, Workloads & Scheduling, Storage

---

## สิ่งที่ต้องมี

- Docker (ทดสอบบน Docker 28 / WSL2, เครื่อง 12 CPU / 15GB RAM ก็เกินพอ)
- `kubectl` และ `kind` ใน `~/.local/bin` (หรืออยู่ใน PATH แล้ว)
- `jq`, `curl`, `openssl`
- `helm` (เฉพาะ cka-b ข้อ 2)

## เริ่มใช้งาน (Quick start)

```bash
cd ~/project/klab

./klab up          # สร้าง cluster1 + cluster2 แล้วเซ็ตโจทย์ทั้ง 17 ข้อ (~2-3 นาที ครั้งแรก)
./klab start       # เริ่มจับเวลา 120 นาที
./klab questions   # ดูรายการข้อสอบทั้งหมด
./klab q 1         # อ่านโจทย์ข้อ 1
```

เตรียม terminal สำหรับทำข้อสอบ:

```bash
export KUBECONFIG=~/project/klab/.state/klab.kubeconfig
alias k=kubectl
k config get-contexts      # มี cluster1 กับ cluster2 เหมือนสอบจริง
```

ทำข้อสอบด้วย kubectl ปกติ แล้วเช็คเวลา/คะแนนเมื่อทำเสร็จ:

```bash
./klab time          # เวลาที่เหลือ
./klab score         # คะแนนรวม + รายละเอียดรายข้อ ราย sub-task (ใช้เวลา ~1-2 นาที)
./klab solution 1    # ดูเฉลยข้อ 1 (จะถามก่อน y/N)
```

## คำสั่งทั้งหมด

| คำสั่ง | ความหมาย |
|---|---|
| `./klab up` | สร้าง kind clusters + เตรียมโจทย์ทั้งหมด (idempotent — รันซ้ำได้) |
| `./klab up --fast` | เหมือน up แต่ข้ามการลง metrics-server (HPA ข้อ 7 จะใช้ไม่ได้) |
| `./klab down` | ลบคลัสเตอร์ทั้งสอง |
| `./klab reset` | down + up — **ล้างคำตอบทั้งหมดแล้วเริ่มชุดใหม่** |
| `./klab start` | เริ่ม/เริ่มนับเวลา 120 นาทีใหม่ |
| `./klab time` | เวลาที่เหลือ |
| `./klab questions` | รายการข้อสอบ (หมายเลข, domain, cluster) |
| `./klab q <n>` | อ่านโจทย์ข้อที่ n |
| `./klab score` | ตรวจคะแนนทุกข้อ + แสดง sub-task ที่ยัง fail |
| `./klab verify <n>` | ตรวจแค่ข้อเดียว (ใช้เช็คตอนทำ ๆ อยู่) |
| `./klab solution <n>` | ดูเฉลย (มี confirm กันกดพลาด) |
| `./klab ssh <node>` | shell เข้าโหนด เหมือน `ssh` ในสอบจริง |
| `./klab sandbox up` | สร้างคลัสเตอร์ `sandbox` (1 control plane + 2 worker) ไม่มีโจทย์ ไว้ฝึกอิสระ พร้อม ingress-nginx และ NGINX Gateway Fabric |
| `./klab sandbox down` | ลบคลัสเตอร์ sandbox (ไม่กระทบ cluster1/cluster2) |
| `./klab sandbox reset` | ลบแล้วสร้าง sandbox ใหม่ให้สะอาด |

โหนดที่ ssh ได้: `cluster1-master1`, `cluster1-worker1`, `cluster2-master1`
(ในโหนดมี `kubectl` และ `crictl`; ที่ cluster2-master1 มี `etcdctl`/`etcdutl` สำหรับข้อ 15)

## ชุดข้อสอบ (cka-a) — 17 ข้อ

| # | โจทย์ | Domain | Cluster |
|---|------|--------|---------|
| 1 | RBAC + ServiceAccount ทีมใหม่ | Cluster Architecture | cluster1 |
| 2 | PV/PVC แบบ hostPath | Storage | cluster1 |
| 3 | StorageClass + dynamic provisioning | Storage | cluster1 |
| 4 | Deployment rollout & rollback | Workloads | cluster1 |
| 5 | Job & CronJob | Workloads | cluster1 |
| 6 | Taints/tolerations/nodeSelector + resources | Workloads | cluster1 |
| 7 | Resource requests + HPA | Workloads | cluster1 |
| 8 | NetworkPolicy (ตรวจด้วยการยิง traffic จริง) | Networking | cluster1 |
| 9 | แก้ Service ที่ route ไม่ถึง pod | Networking | cluster1 |
| 10 | หาสาเหตุ CrashLoopBackOff | Troubleshooting | cluster1 |
| 11 | แก้ Pod ค้าง Pending | Troubleshooting | cluster1 |
| 12 | แก้ liveness probe ที่ kill pod ตัวเอง | Troubleshooting | cluster1 |
| 13 | Control-plane component ล่ม — **cluster2** | Troubleshooting | cluster2 |
| 14 | Ingress + TLS secret | Networking | cluster1 |
| 15 | etcd snapshot & restore (**cluster2**) | Cluster Architecture | cluster2 |
| 16 | CRD + mini operator | Cluster Architecture | cluster1 |
| 17 | Kustomize overlay (ห้ามแก้ base) | Cluster Architecture | cluster1 |

หมายเหตุ: ข้อ 13 ทำให้ cluster2 ไม่มี scheduler ตั้งแต่เริ่มสอบ (โจทย์ตั้งใจ)
— แก้ข้อ 13 ให้เสร็จก่อนทำงานอื่นบน cluster2 ส่วน cluster1 (3 nodes:
master1 + worker1 + worker2) ไม่ได้รับผลกระทบ

สัดส่วนโดเมนอิง curriculum ปัจจุบัน (แก้ล่าสุด ก.พ. 2025):
Troubleshooting 30% / Cluster Architecture 25% / Networking 20% /
Workloads 15% / Storage 10%

## ชุดข้อสอบ (cka-b) — 13 ข้อ

หัวข้อที่ไม่ซ้ำกับ cka-a เลือกชุดด้วยตัวแปร `KLAB_SET`:

```bash
export KLAB_SET=cka-b   # มีผลกับทุกคำสั่ง klab ใน shell นี้
./klab reset            # ลบคลัสเตอร์เดิม (คำตอบเดิมหายหมด) แล้วเริ่มชุด cka-b
./klab start
```

กลับไปชุดแรก: `unset KLAB_SET` แล้ว `./klab reset`

| # | โจทย์ | Domain | Cluster |
|---|------|--------|---------|
| 1 | ออก client certificate ให้ user ใหม่ (CSR + kubeconfig) | Cluster Architecture | cluster1 |
| 2 | Helm: install / upgrade / rollback / template | Cluster Architecture | cluster1 |
| 3 | Static pod + ไล่ลบ pod ที่ลบแล้วกลับมาเอง | Cluster Architecture | cluster1 |
| 4 | ConfigMap & Secret (env, volume, immutable) | Workloads | cluster1 |
| 5 | Init container + native sidecar | Workloads | cluster1 |
| 6 | DaemonSet ทุกโหนด + PriorityClass | Workloads | cluster1 |
| 7 | ย้าย Ingress ไป Gateway API (HTTPS + แบ่ง traffic) | Networking | cluster1 |
| 8 | NodePort / headless / ExternalName + DNS | Networking | cluster1 |
| 9 | StatefulSet + volumeClaimTemplates | Storage | cluster1 |
| 10 | กู้ข้อมูลจาก PV ที่ค้าง Released | Storage | cluster1 |
| 11 | Deployment ไม่มี pod เพราะ ResourceQuota + LimitRange | Troubleshooting | cluster1 |
| 12 | logs, `--previous`, `top` + rollout ที่พังสองจุด | Troubleshooting | cluster1 |
| 13 | โหนด NotReady (kubelet) | Troubleshooting | cluster2 |

แนะนำให้ `reset` ทุกครั้งที่สลับชุด: ข้อ 13 ของทั้งสองชุดทำให้ cluster2 พังโดยตั้งใจ
(cka-a: scheduler, cka-b: kubelet) ถ้าข้ามไปโดยยังไม่แก้ อีกชุดจะ setup ไม่สำเร็จหรือทำต่อไม่ได้

## เทคนิคทำข้อสอบ (ใช้ได้กับของจริง)

- **ทำแบบ 3-pass**: รอบแรกเก็บข้อง่าย รอบสองกลับมาทำข้อที่ติด flag ไว้
  เหลือเวลาท้าย ๆ เอาไปตรวจทาน
- `alias k=kubectl` ตั้งไว้ก่อนเริ่ม
- เช็ค context ทุกครั้งก่อนทำ: `k config current-context` — ข้อ 13, 15 อยู่ cluster2
- ข้อ troubleshoot เริ่มจาก `kubectl get events`, `kubectl logs`, `kubectl describe` เสมอ
- จำ imperative commands: `k create role/rb/clusterrole/clusterrolebinding`,
  `k set image`, `k rollout undo`, `k taint`, `k cordon/drain`
- สอบจริงเปิด kubernetes.io/docs ได้ — ฝึกหา doc ให้เร็วด้วย

## เพิ่มข้อสอบเอง / สร้างชุดใหม่

อ่าน `scenarios/AUTHORING.md` — แต่ละข้อคือโฟลเดอร์ใน `scenarios/<ชื่อชุด>/` ที่มี 5 ไฟล์:

```
meta         domain + context
question.md  โจทย์ (3-5 subtasks, ไม่มี hint)
setup.sh     เตรียมสถานะเริ่มต้น (idempotent)
verify.sh    ตรวจอัตโนมัติ (PASS/FAIL ต่อ subtask)
solution.md  เฉลยละเอียด
```

เขียนเสร็จรัน `./klab reset` แล้วข้อใหม่จะถูกติดตั้งเข้าคลัสเตอร์ทันที
(ชุดใหม่ทำโฟลเดอร์ `scenarios/<ชื่อชุด>/` แล้วรันด้วย `KLAB_SET=<ชื่อชุด> ./klab up`)

## โครงสร้างโปรเจกต์

```
klab              CLI หลัก
lib/common.sh     helper ร่วม (k1/k2, kssh, check/check_eq/check_contains)
clusters/         kind cluster configs (cluster1 = cp+2 workers, cluster2 = cp, sandbox = cp+2 workers)
                  cluster1 + sandbox ใช้ Calico เป็น CNI (disableDefaultCNI) เพื่อให้ NetworkPolicy บังคับใช้จริง
scenarios/cka-a/  ชุดข้อสอบ 17 ข้อ
scenarios/cka-b/  ชุดข้อสอบ 13 ข้อ
scenarios/AUTHORING.md  contract สำหรับเขียนข้อใหม่
.state/           kubeconfig รวม (klab.kubeconfig), timer, setup logs
```

## CNI: Calico (สำหรับ NetworkPolicy)

cluster1 และ sandbox สร้างด้วย `disableDefaultCNI: true` แล้ว klab ลง Calico
(`CALICO_VERSION` ในสคริปต์ `klab`) ให้อัตโนมัติหลังสร้างคลัสเตอร์ — NetworkPolicy
จึงบล็อก traffic จริง (ข้อ 8 ตรวจด้วยการยิง traffic) ส่วน cluster2 ยังใช้ kindnet

คลัสเตอร์ที่สร้างไว้ก่อนเปลี่ยนมาใช้ Calico ยังเป็น kindnet อยู่ (`klab up` จะเตือน)
ต้องสร้างใหม่: `./klab reset` (ล้างคำตอบทั้งหมด) หรือ `./klab sandbox reset`

### Ingress และ Gateway ใน sandbox

`./klab sandbox up` ลง controller จริงให้ทั้งสองแบบ จึงยิง traffic ทดสอบได้:

- **Ingress**: ingress-nginx, `ingressClassName: nginx`, NodePort คงที่ 30080 (HTTP) / 30443 (HTTPS)
- **Gateway API**: NGINX Gateway Fabric, `gatewayClassName: nginx` — แต่ละ Gateway ได้ Service
  แบบ NodePort ของตัวเอง ใน namespace เดียวกับ Gateway (พอร์ตสุ่ม ดูด้วย `kubectl get svc`)

ทดสอบ: `curl -H 'Host: <host>' http://<node INTERNAL-IP>:30080/`
ถ้า sandbox มีอยู่แล้ว รัน `./klab sandbox up` ซ้ำเพื่อลงเพิ่มได้โดยไม่ต้องลบคลัสเตอร์
(เฉพาะ sandbox — cluster1/cluster2 ไม่มี controller)

## ขอบเขต v1 (ข้อจำกัดที่ควรรู้)

- **ไม่จำลอง kubeadm build/upgrade และ HA control plane** — kind สร้างคลัสเตอร์
  มาให้แล้ว และไม่รองรับ upgrade ในที่; ข้อ etcd จึงครอบ snapshot/restore ลง
  data dir ใหม่ (เหมือนที่ข้อสอบถามจริง) แต่ไม่ restore ทับคลัสเตอร์ที่ใช้อยู่
- cka-a ข้อ 14 (Ingress) และ cka-b ข้อ 7 (Gateway API) ตรวจจาก manifest fields — ไม่มี ingress/gateway controller
  ซึ่งตรงกับสอบจริงที่ให้คะแนนที่ resource ที่สร้าง
- คะแนนนับทุก sub-task เท่ากัน (ข้อสอบจริงมี weight ต่อข้อ)
- ใช้เนื้อหาสาธารณะเท่านั้น: สไตล์โจทย์อิง CKA curriculum ที่เผยแพร่และ
  ข้อมูลสาธารณะเกี่ยวกับรูปแบบข้อสอบ ไม่ได้คัดลอกเนื้อหาจากแหล่งที่ต้องซื้อ
