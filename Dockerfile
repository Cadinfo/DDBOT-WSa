# 使用官方轻量级 Go 语言镜像作为构建基础
FROM golang:1.21-alpine AS builder

# 设置工作目录
WORKDIR /app

# 复制项目源代码到容器中
COPY . .

# 编译 DDBOT-WSa
# -o DDBOT: 指定输出文件名为 DDBOT
# . : 编译当前目录下的 Go 项目
RUN CGO_ENABLED=0 go build -o DDBOT .

# 使用一个更小的 alpine 镜像作为最终运行环境
FROM alpine:latest

# 设置时区（可选，但推荐）
RUN apk --no-cache add ca-certificates tzdata
ENV TZ=Asia/Shanghai

# 将编译好的二进制文件从构建阶段复制过来
COPY --from=builder /app/DDBOT /usr/local/bin/DDBOT

# 设置容器启动时执行的命令
CMD ["DDBOT"]
