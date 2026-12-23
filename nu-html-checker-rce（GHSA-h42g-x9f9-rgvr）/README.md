# Nu Html Checker Schema 注入 RCE（GHSA-h42g-x9f9-rgvr）

## 漏洞

Nu Html Checker（W3C 的 v.Nu HTML 校验器）在 Web 服务模式下，`schema` / `preset` 请求参数会被
当作校验规则地址直接加载，没有任何来源限制（`data:` URI 也接受）。如果传入的是一份 Schematron
规则，服务端会把它编译成 XSLT 交给内置的 **Saxon 9.1** 执行 —— 该版本默认允许反射式 Java
扩展函数（命名空间 URI 形如 `java:java.lang.Runtime`），XPath 里可直接调用 `Runtime.exec()`。

另外 `unparsed-text()` 不受 vnu 自定义 URIResolver 限制，可直接读取校验器进程有权限的本地文件
（例如 `/flag`）。

- 受影响：`< 26.12.22`（npm `vnu-jar`、Maven `nu.validator:validator`）
- 修复：`26.12.22`（服务端只允许内置 schema，内置 jing 去掉 Schematron，不再打包 Saxon）
- 前提：以 Web 服务方式运行（`nu.validator.servlet.Main` / `vnu.war` / Docker 镜像 / npm `vnu-jar`）
- 命令行 `vnu` / `java -jar vnu.jar` 单独使用不算受影响（`--schema` 由运行者本人提供），
  但把它封装成 Web 服务对外收 schema 的同样会中

## 复现

```bash
docker compose up -d --build
./verify.sh
```

`verify.sh` 会同时起漏洞版（26.12.17，`127.0.0.1:28190`）和修复版（26.12.22，`127.0.0.1:28191`）做对照。

手动验证：

```bash
# 漏洞版：用 schema=data: 的 Schematron 读 /flag 并回显
python3 exploit/poc.py --target http://127.0.0.1:28190

# RCE：容器内执行命令
python3 exploit/poc.py --target http://127.0.0.1:28190 --cmd 'touch /tmp/vnu_pwned'
docker compose exec vuln ls -l /tmp/vnu_pwned

# 修复版：应返回 Only built-in schemas are supported.
python3 exploit/poc.py --target http://127.0.0.1:28191
```

预期输出（漏洞版）：

```
FLAG: hexc2{verify-local-0000}
```

修复版：

```
not_vulnerable: Only built-in schemas are supported.
```

## 说明

- 容器内 flag 由 `LAB_FLAG` 环境变量写入 `/flag`（没有传时随机生成一个 `hexc2{...}`）。
- 请求必须是 `POST /` 的 `multipart/form-data`（`doc` 文件字段 + `out=gnu`），并带 `laxtype=1`
  —— 否则 `allowRnc=true` 会把 `application/xml` 判为 “Non-RNC Content-Type” 致命错误。
- Schematron 使用旧命名空间 `http://www.ascc.net/xml/schematron`（不是 ISO 命名空间），
  `<pattern>` 必须带 `name` 属性。
- Java 命名空间不能靠 XML 的 `xmlns:rt`，要在 schema 里写 `<ns prefix="rt" uri="java:java.lang.Runtime"/>`。
- `unparsed-text('/flag')` 会报 “URI is not absolute”，要写 `file:///flag`。

## 修复建议

- 升级到 Nu Html Checker 26.12.22 及以上。
- 短期：反向代理层拒绝 `schema` / `preset` 参数为空或不等于内置白名单的请求（POST body 也要拦）。
- 服务按不可信输入对待：限制其网络可达范围、降权运行、别让同宿主机敏感文件可读。

## 来源

- Advisory：https://github.com/validator/validator/security/advisories/GHSA-h42g-x9f9-rgvr
- 修复提交：`cf8fa88` / `d604c23` / `f180e4c`
- 在线靶场：https://hexc2.com/laboratory/targets/167
- 仓库：https://github.com/hexc2/HexC2-Vuln
