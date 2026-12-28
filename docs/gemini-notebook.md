# Gemini Notebook 接口登录

让本机的命令行和 agent 用你的个人 Google 账号访问 [Gemini Notebook 接口](https://developers.google.com/notebook/docs)。
每台 Mac 做一次。`gcloud` 由 rebuild 安装，下面几步要手动做：创建客户端只能在 Google 控制台完成，
授权要本人在浏览器里同意。登录信息只保存在本机，不纳入仓库。

只支持个人 Google 账号，公司 Workspace 账号会被拒绝。

## 步骤

1. 用个人账号打开一次 [notebook.google.com](https://notebook.google.com)。

2. 用同一个账号打开[个人模式设置页](https://console.cloud.google.com/auth/overview/personal)，创建登录客户端：
   - 选择项目：创建新项目。
   - 应用类型：桌面应用。
   - 名称：`gemini-notebook`。这是客户端的名称，项目名会自动定为 `personal-mode-app`。
   - 勾选“将此客户端用于 AI 赋能的智能体”和用户数据政策，点继续。
   - 点下载 JSON。窗口关闭后不能再下载。

3. 把下载的文件移到单独的目录：

   ```bash
   mkdir -p ~/.config/gcloud-notebook
   mv ~/Downloads/client_secret_*.json ~/.config/gcloud-notebook/client_secret.json
   chmod 600 ~/.config/gcloud-notebook/client_secret.json
   ```

4. 登录 `gcloud`，并在新项目里开通接口：

   ```bash
   gcloud auth login
   gcloud services enable notebook.googleapis.com \
     --project="$(jq -r .installed.project_id ~/.config/gcloud-notebook/client_secret.json)"
   ```

5. 单独登录 notebook 接口，在浏览器里选同一个账号，勾上全部权限：

   ```bash
   CLOUDSDK_CONFIG="$HOME/.config/gcloud-notebook" gcloud auth application-default login \
     --client-id-file="$HOME/.config/gcloud-notebook/client_secret.json" \
     --scopes="https://www.googleapis.com/auth/cloud-platform,https://www.googleapis.com/auth/notebook"
   ```

## 检查

输出 `200` 就是可用。命令只读取列表，不显示令牌和 notebook 标题：

```bash
curl -s -o /dev/null -w '%{http_code}\n' "https://notebook.googleapis.com/v1/notebooks?pageSize=1" \
  -H @<(printf 'Authorization: Bearer %s' \
    "$(CLOUDSDK_CONFIG="$HOME/.config/gcloud-notebook" gcloud auth application-default print-access-token)")
```

## 说明

- 浏览器显示“已阻止此应用”：登录命令漏了 `--client-id-file`。
  `gcloud` 自带的客户端[不能申请 Google Cloud 以外的权限](https://docs.cloud.google.com/docs/authentication/troubleshoot-adc)。
- `mv` 报错：下载目录里有多个 `client_secret_` 开头的文件，改用具体的文件名。
- `CLOUDSDK_CONFIG` 指定单独的目录，因为这种登录会覆盖默认目录里已有的同类登录。
- `gcloud` 要求同时授权 `cloud-platform`，所以这份登录也能访问该账号的其他 Cloud 项目。不要分享这个目录。
- [个人模式](https://support.google.com/cloud/answer/15544987#personal-mode-onboarding)只允许创建者自己的账号登录，
  不用审核，登录不会 7 天过期。半年不用或撤销授权后，重做第 5 步。
