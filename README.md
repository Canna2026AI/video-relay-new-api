# 国模第一梯队视频中转站

<img src="./brand-logo.png" width="88" height="88" alt="国模第一梯队视频中转站 Logo" />

本项目提供视频模型中转站的容器部署配置和调用示例，使用官方 [New API](https://github.com/QuantumNous/new-api) `v1.0.0-rc.52` 镜像。现有正式站使用 Neon PostgreSQL，在新加坡运行，提供 `wan3.0-video`。API 基础地址为 `https://video-relay-new-api.vercel.app/v1`，客户端使用该站发放的 New API 密钥调用。[打开正式站](https://video-relay-new-api.vercel.app)

## 一、配置视频渠道

在 New API 后台进入「渠道」，为每个上游创建独立渠道，并将上游凭据填进相应渠道。先开通所需模型的官方 API 权限。

1. **Seedance 2.5**。渠道选「豆包视频」，基础地址用 `https://ark.cn-beijing.volces.com`，填火山方舟 API Key。模型填 `doubao-seedance-2-5-260628`。如果你的方舟账号使用推理接入点，在渠道的模型映射中，把这个模型名映射到方舟控制台的 `ep-…` 接入点 ID。[火山方舟模型列表](https://console.volcengine.com/ark/region%3Acn-beijing/docs/model-list)
2. **即梦 AI**。渠道选「即梦」，基础地址用 `https://visual.volcengineapi.com`，密钥按 `AccessKeyID|SecretAccessKey` 填写。模型填账号实际开通的 `req_key`，例如 3.0 Pro SP 的 `ti2v_v30_pro_jimeng`。如果你用的是即梦网页中的 Seedance 2.5，使用上面的火山方舟渠道接入该模型。[即梦视频 3.0 Pro SP 接口](https://docs.volcengine.com/docs/jimeng-ai/jimeng-ai-video-generation-30-pro-interface-documentation-sp?lang=zh) · [New API 即梦适配器](https://github.com/QuantumNous/new-api/blob/v1.0.0-rc.52/plugins/tasks/jimeng/plugin.js)
3. **万相 Wan 3.0**。渠道选「阿里百炼」，填 DashScope API Key。模型填 `wan3.0-video`，或者账号已开通的 `wan3.0-video-prime`。基础地址按百炼控制台提供的地域和工作空间域名填写，只填 `https://域名`。北京工作空间形如 `https://<WorkspaceId>.cn-beijing.maas.aliyuncs.com`。[万相 3.0 官方文档](https://help.aliyun.com/zh/model-studio/wan3-video-generation-guide)

在「模型定价」确认每个渠道的计费。正式站的阿里百炼渠道按视频秒数计费，480P、720P、1080P 分别为 $0.05、$0.10、$0.20 每秒。客户端使用 New API 密钥，上游密钥留在各自渠道。

## 二、提交、查询和下载

将 `NEW_API_KEY` 设置为你的 New API 密钥。提交示例会生成一段 2 秒的 480P 视频。

```sh
BASE_URL=https://video-relay-new-api.vercel.app/v1

curl --fail-with-body "$BASE_URL/videos" \
  -H "Authorization: Bearer $NEW_API_KEY" \
  -H 'Content-Type: application/json' \
  --data '{"model":"wan3.0-video","prompt":"雨后街角的咖啡馆，镜头缓慢推进","seconds":2,"resolution":"480P","ratio":"16:9"}'
```

保存提交结果中的 `id`，每隔 5～10 秒查询一次，直到返回 `completed` 或 `failed`。后台「任务日志」也可以查看状态和失败原因。

```sh
TASK_ID=替换成提交返回的任务ID

curl --fail-with-body "$BASE_URL/videos/$TASK_ID" \
  -H "Authorization: Bearer $NEW_API_KEY"

curl "$BASE_URL/videos/$TASK_ID/content" \
  -H "Authorization: Bearer $NEW_API_KEY" \
  --fail --output video.mp4
```

## 三、开通试用账号

1. 在「管理员 → 用户 → 添加用户」创建普通用户，设置初始密码。打开该用户的编辑面板，在「调整额度」中分配试用余额。
2. 对方登录正式站，在「API 密钥 → 创建 API 密钥」创建自己的 Key。分组选 `default`，模型权限可限制为 `wan3.0-video`，并可设置 Key 的额度上限。
3. 已经拿到一把可用 Key 的用户可以直接调用 API。公开注册当前关闭。需要自助注册时，可在「系统设置 → 身份验证 → 基本身份验证」开启「注册已启用」。

管理员也可以用自己的账户为每位测试者单独创建一把限额 Key。使用这种方式时，各 Key 的调用都消耗管理员账户的余额。

## 四、部署自己的实例

1. 克隆本仓库，在项目目录执行 `npx --yes vercel@59.19.0 link`，连接你自己的 Vercel 项目。仓库内的 `vercel.json` 已选择容器运行时和 `sin1` 区域。
2. 准备 PostgreSQL 数据库。在 Vercel 项目的 Production 环境配置下列变量，然后执行 `npx --yes vercel@59.19.0 deploy --prod --yes`。
3. 部署完成后打开自己的站点，按初始化向导创建管理员。在「系统设置 → 站点与品牌 → 系统信息」设置名称、公开服务器地址和徽标 URL，再配置视频渠道及模型定价。

| 环境变量 | 填写内容 |
| --- | --- |
| `SQL_DSN` 或 `DATABASE_URL` | 你自己的 PostgreSQL 连接串。应用优先读取 `SQL_DSN`。 |
| `SESSION_SECRET` | 自己生成的随机会话密钥，可用 `openssl rand -hex 32`。 |
| `CRYPTO_SECRET` | 另行生成的随机签名密钥。 |
| `PORT` | `3000`。 |
| `SESSION_COOKIE_TRUSTED_URL` | 自己站点的正式 HTTPS 域名，例如 `https://your-site.vercel.app`。 |

如需部署预览，配置 Preview 环境变量后运行 `npx --yes vercel@59.19.0 deploy --target preview --yes`。正式站的账户、余额、渠道和定价由数据库管理。新实例需配置自己的数据库和上游 API 凭据。[Vercel 容器运行时](https://vercel.com/docs/functions/runtimes/container)
