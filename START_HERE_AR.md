# ابدأ من هنا — الأسبوع الأول: Linux وVMs وAnsible

## هدف المشروع

إنشاء بيئة On-Premises مصغّرة وقابلة لإعادة البناء تتكون من:

| الجهاز | العنوان الثابت | الوظيفة |
|---|---:|---|
| control | 192.168.56.10 | Ansible control node |
| web1 | 192.168.56.11 | Nginx managed node |
| web2 | 192.168.56.12 | Nginx managed node |

المشروع يثبت عملياً مهارات: Linux administration، virtual machines، static networking، SSH، users/groups/permissions، systemd، journald، Nginx، UFW، وAnsible.

## المتطلبات على جهازك

- VirtualBox
- Vagrant 2.4 أو أحدث
- OpenSSH client وفيه `ssh-keygen`
- يفضل 8 GB RAM أو أكثر، مع قرابة 4 GB متاحة للمختبر
- تفعيل Hardware Virtualisation من BIOS/UEFI

## التنفيذ على Windows PowerShell

افتح PowerShell داخل مجلد المشروع، ثم نفّذ:

```powershell
vagrant --version
VBoxManage --version
powershell -ExecutionPolicy Bypass -File scripts/generate-lab-key.ps1
vagrant up --provider=virtualbox
vagrant status
vagrant ssh control
```

## التنفيذ على Linux أو macOS أو Git Bash

```bash
vagrant --version
VBoxManage --version
bash scripts/generate-lab-key.sh
vagrant up --provider=virtualbox
vagrant status
vagrant ssh control
```

## داخل جهاز control

```bash
cd /vagrant/ansible
ansible --version
ansible-inventory --graph
ansible lab -m ping
ansible-playbook --syntax-check playbooks/site.yml
ansible-playbook playbooks/site.yml
bash /vagrant/scripts/verify-lab.sh
```

## اختبار Idempotence

شغّل الـplaybook مرة ثانية:

```bash
ansible-playbook playbooks/site.yml
```

الهدف أن تكون قيمة `changed` صفراً أو لا توجد تغييرات غير ضرورية.

## افتح الخدمات من جهازك

- `http://127.0.0.1:8081` لخادم web1
- `http://127.0.0.1:8082` لخادم web2
- `http://127.0.0.1:8081/healthz`
- `http://127.0.0.1:8082/healthz`

## اجمع أدلة المشروع

من داخل control:

```bash
bash /vagrant/scripts/collect-evidence.sh
```

ستجد ملفات النتائج داخل مجلد `evidence/` على جهازك. راجعها قبل رفعها إلى GitHub، ولا ترفع مفاتيح SSH أو أي بيانات حساسة.

## أول نقطة تحقق

بعد تنفيذ `vagrant up`، احتفظ بمخرجات الأوامر التالية:

```bash
vagrant status
vagrant ssh control -c "hostname; ip -br address"
vagrant ssh web1 -c "hostname; ip -br address"
vagrant ssh web2 -c "hostname; ip -br address"
```

عند وجود خطأ، افتح `docs/04-troubleshooting.md` واتبع التسلسل: connectivity ثم process ثم port ثم logs ثم configuration.
