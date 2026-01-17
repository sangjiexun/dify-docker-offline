# Dify 单机部署测试方案

## 测试环境要求

- 操作系统: Windows 10/11, Linux, macOS
- Docker: 20.10+
- Docker Compose: 2.0+
- 内存: 至少 4GB RAM
- 磁盘空间: 至少 20GB 可用空间

## 测试步骤

### 1. 准备工作

确保已安装Docker和Docker Compose:

```bash
docker --version
docker compose version
```

### 2. 加载镜像

使用提供的脚本加载镜像:

Windows:
```cmd
build-images.bat
```

Linux/Mac:
```bash
chmod +x build-images.sh
./build-images.sh
```

### 3. 部署服务

使用提供的脚本部署服务:

Windows:
```cmd
deploy-standalone.bat
```

Linux/Mac:
```bash
chmod +x deploy-standalone.sh
./deploy-standalone.sh
```

### 4. 验证部署

#### 4.1 检查容器状态

```bash
docker compose ps
```

所有服务应该显示为 "Up" 状态。

#### 4.2 查看服务日志

```bash
docker compose logs -f
```

#### 4.3 访问Web界面

在浏览器中打开: http://localhost

#### 4.4 测试API健康检查

```bash
curl http://localhost/health
```

### 5. 功能测试

#### 5.1 创建应用

1. 访问 http://localhost
2. 注册或登录账号
3. 创建新的应用
4. 配置应用参数
5. 测试应用功能

#### 5.2 测试知识库

1. 创建知识库
2. 上传文档
3. 测试文档检索
4. 验证搜索结果

#### 5.3 测试工作流

1. 创建工作流
2. 添加节点
3. 配置节点参数
4. 测试工作流执行

#### 5.4 测试API调用

```bash
# 获取API密钥
# 在Web界面中创建应用并获取API密钥

# 测试API调用
curl -X POST http://localhost/v1/chat-messages \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "inputs": {},
    "query": "你好",
    "response_mode": "blocking",
    "conversation_id": "",
    "user": "test-user"
  }'
```

### 6. 性能测试

#### 6.1 并发测试

使用Apache Bench进行并发测试:

```bash
ab -n 1000 -c 10 http://localhost/
```

#### 6.2 响应时间测试

```bash
for i in {1..10}; do
  time curl http://localhost/health
done
```

### 7. 监控和日志

#### 7.1 查看资源使用

```bash
docker stats
```

#### 7.2 查看特定服务日志

```bash
docker compose logs -f api
docker compose logs -f worker
docker compose logs -f web
```

#### 7.3 查看数据库状态

```bash
docker compose exec db psql -U postgres -d dify -c "SELECT version();"
```

### 8. 故障排查

#### 8.1 服务无法启动

```bash
docker compose logs [service_name]
```

#### 8.2 数据库连接失败

```bash
docker compose exec db psql -U postgres -d dify
```

#### 8.3 Redis连接失败

```bash
docker compose exec redis redis-cli -a difyai123456 ping
```

#### 8.4 Weaviate连接失败

```bash
curl http://localhost:8080/v1/.well-known/ready
```

### 9. 清理环境

使用提供的清理脚本:

Windows:
```cmd
cleanup.bat
```

Linux/Mac:
```bash
chmod +x cleanup.sh
./cleanup.sh
```

### 10. 测试报告模板

```markdown
# Dify 单机部署测试报告

## 测试环境
- 操作系统:
- Docker版本:
- 内存:
- 磁盘空间:

## 测试结果

### 部署测试
- [ ] 镜像加载成功
- [ ] 服务启动成功
- [ ] 所有容器运行正常

### 功能测试
- [ ] Web界面可访问
- [ ] 用户注册/登录正常
- [ ] 应用创建功能正常
- [ ] 知识库功能正常
- [ ] 工作流功能正常
- [ ] API调用正常

### 性能测试
- [ ] 并发测试通过
- [ ] 响应时间符合预期
- [ ] 资源使用正常

### 问题记录
1.
2.
3.

## 测试结论
```

## 常见问题

### Q1: 端口被占用

A: 修改docker-compose.yaml中的端口映射，将80端口改为其他端口。

### Q2: 内存不足

A: 减少服务副本数量或增加系统内存。

### Q3: 镜像加载失败

A: 检查镜像文件是否完整，重新下载或构建镜像。

### Q4: 服务启动缓慢

A: 检查系统资源使用情况，增加资源分配。

## 注意事项

1. 生产环境请修改默认密码和密钥
2. 定期备份数据库数据
3. 监控系统资源使用情况
4. 及时更新镜像版本
5. 配置适当的日志级别