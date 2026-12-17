# 把模板复制到自己的 GitHub

仅选择含 README.md、Sources、config 的模板根目录。不要选择它的上级文件夹。默认 .gitignore 排除个人素材、个人配置、.env、.build、dist 和应用包。上传前仍要检查要公开的文件及历史。

## 已经有本地 Git 仓库

1. 在 GitHub Desktop 登录自己的账号，点击 File → Add Local Repository…，选择 OpenPet-Desktop，点击 Add Repository。
2. 在 History 检查首次提交，在 Changes 检查本地变更。只要是已经提交的模板，Changes 为空就是正常情况。
3. 点击 Publish repository，仓库名可填 OpenPet-Desktop。确认目标账号，建议第一次保留 Keep this code private，点击 Publish Repository。
4. 点击 View on GitHub。检查 README、示例和 Actions，确认没有私人文件后，按需在仓库 Settings → General → Danger Zone 更改可见性。公开前请确认提交历史也可以公开。
5. 以后只需在 Changes 勾选要共享的文件，填写说明，Commit to main，再 Push origin。

参见 [GitHub Desktop 官方指南](https://docs.github.com/en/desktop/adding-and-cloning-repositories/adding-an-existing-project-to-github-using-github-desktop)。

## 命令行方式

与上面的方法二选一。先在 GitHub 创建空仓库，不添加 README、许可证和 .gitignore。进入已有本地仓库，检查分支、提交和远端。

```bash
git status --short
git log -1 --stat
git remote -v
make audit
```

确认没有 origin 后，将下方 YOUR_ACCOUNT 换成真实账号或直接使用 GitHub 提供的地址。

```bash
git remote add origin https://github.com/YOUR_ACCOUNT/OpenPet-Desktop.git
git push -u origin main
```

请使用正常的 GitHub 登录流程。不要把令牌写进地址或文件。若已有 origin，请先核对它指向的仓库。不要强制推送。参见 [GitHub 命令行指南](https://docs.github.com/en/migrations/importing-source-code/using-the-command-line-to-import-source-code/adding-locally-hosted-code-to-github)。

## 只有源码 ZIP

解压到独立目录，进入包含 README.md 的这一层。ZIP 不带 .git。若尚未初始化，先运行以下命令，再按上面的方式发布。首次提交前检查 Git 使用的姓名与邮箱是否愿意公开。

```bash
git init -b main
git add .
make setup
make audit
git diff --cached --stat
git commit -m "Initial template"
```

若只是分享干净源码，可在已提交的项目中执行 `git archive --format=zip --prefix=OpenPet-Desktop/ -o OpenPet-Desktop.zip HEAD`。不要把本地工作文件夹整体压缩后上传。
