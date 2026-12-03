# ==========================================
# 第一阶段：构建阶段 (Builder)
# ==========================================
# 使用较新的 Go 版本镜像，确保满足项目 go.mod 的要求
FROM golang:1.23-alpine AS builder

# 设置工作目录
WORKDIR /app

# 设置 Go 模块代理，加速依赖下载（如果在国外服务器构建，可注释掉这行）
ENV GOPROXY=https://goproxy.cn,direct

# 将项目所有代码复制到容器中
COPY . .

# 编译 DDBOT-WSa
# 1. CGO_ENABLED=0: 禁用 CGO，生成纯静态二进制文件，避免运行环境缺少依赖
# 2. -tags nocv: 必须添加！禁用人脸识别/OpenCV 相关功能，否则会因缺少 C++ 库报错
# 3. ./cmd: 指定 main 包所在的目录
# 4. -o DDBOT: 指定输出的可执行文件名为 DDBOT
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -tags nocv -o DDBOT ./cmd

# ==========================================
# 第二阶段：运行阶段 (Runner)
# ==========================================
# 使用极小的 alpine 镜像作为最终运行环境
FROM alpine:latest

# 安装必要的证书和时区数据
# ca-certificates: 用于发起 HTTPS 请求（如获取B站、斗鱼信息）
# tzdata: 用于设置正确的时区
RUN apk --no-cache add ca-certificates tzdata

# 设置时区为上海
ENV TZ=Asia/Shanghai

# 设置工作目录（DDBOT 运行后生成的配置文件会保存在这里）
WORKDIR /app

# 从构建阶段将编译好的二进制文件复制过来
COPY --from=builder /app/DDBOT /usr/local/bin/DDBOT

# 容器启动时执行的命令
CMD ["DDBOT"]
