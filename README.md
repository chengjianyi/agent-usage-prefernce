# agent-usage-prefernce

个人 Agent 开发、Code Review 与实验评估通用偏好（`always_on` 规则加密备份仓库）。

- 仓库仅存放 OpenSSL AES-256-CBC（PBKDF2 100,000 次迭代 + Base64）密文，**不包含明文与口令**。

## 一键解密安装到本地

```bash
./scripts/sync_tips.sh install
```

默认安装到 `~/.gemini/config/rules/dev-review-eval-tips.md`（可通过 `TARGET_RULE_PATH` 覆盖）。

## 仅查看解密内容

```bash
./scripts/sync_tips.sh decrypt
```

## 本地修改后重新加密推送

```bash
./scripts/sync_tips.sh encrypt
git add rules/dev-review-eval-tips.md.enc
git commit -m "chore: update encrypted preference tips"
git push
```

## 环境说明

- 需使用支持 `-pbkdf2` 的 OpenSSL 3 / 1.1+（macOS 若系统默认 `openssl` 为 LibreSSL，可通过 `brew install openssl@3` 或 `OPENSSL_BIN=/path/to/openssl` 指定）。
