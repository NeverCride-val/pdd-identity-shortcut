.class public Lcom/example/pddidentity/MainActivity;
.super Landroid/app/Activity;

.source "MainActivity.java"


# direct methods
.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Landroid/app/Activity;-><init>()V
    return-void
.end method


# virtual methods
.method protected onCreate(Landroid/os/Bundle;)V
    .locals 5

    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    # 检查拼多多是否安装
    invoke-virtual {p0}, Landroid/app/Activity;->getPackageManager()Landroid/content/pm/PackageManager;
    move-result-object v0
    const-string v1, "com.xunmeng.pinduoduo"
    invoke-virtual {v0, v1}, Landroid/content/pm/PackageManager;->getLaunchIntentForPackage(Ljava/lang/String;)Landroid/content/Intent;
    move-result-object v0

    if-nez v0, :has_pdd

    # 未安装 / 被停用 → Toast 提示后结束
    const-string v1, "未检测到拼多多，请先安装并启用拼多多"
    const/4 v2, 0x1
    invoke-static {p0, v1, v2}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;
    move-result-object v0
    invoke-virtual {v0}, Landroid/widget/Toast;->show()V
    invoke-virtual {p0}, Landroid/app/Activity;->finishAndRemoveTask()V
    return-void

    :has_pdd
    # 1) 先拉起拼多多主界面：冷启动时预热进程（热启动时只是切到前台）
    const v2, 0x10000000
    invoke-virtual {v0, v2}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;
    invoke-virtual {p0, v0}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V

    # 2) 紧接着发深链：拼多多已在前台/已就绪时直接路由到「取快递」页
    invoke-virtual {p0}, Lcom/example/pddidentity/MainActivity;->sendDeepLink()V

    # 3) 1200ms 后再补发一次深链（冷启动预热完成后再路由），2200ms 后结束自己
    new-instance v0, Landroid/os/Handler;
    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;
    move-result-object v1
    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    new-instance v1, Lcom/example/pddidentity/MainActivity$1;
    invoke-direct {v1, p0}, Lcom/example/pddidentity/MainActivity$1;-><init>(Lcom/example/pddidentity/MainActivity;)V
    const-wide/16 v2, 0x4b0
    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    const-wide/16 v2, 0x7d0
    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    new-instance v1, Lcom/example/pddidentity/MainActivity$2;
    invoke-direct {v1, p0}, Lcom/example/pddidentity/MainActivity$2;-><init>(Lcom/example/pddidentity/MainActivity;)V
    const-wide/16 v2, 0xaf0
    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    return-void
.end method

.method public sendDeepLink()V
    .locals 6

    # 依次尝试 3 个深链，成功即返回
    const/4 v0, 0x3
    new-array v1, v0, [Ljava/lang/String;

    const/4 v2, 0x0
    const-string v3, "pinduoduo://com.xunmeng.pinduoduo/mdkd/package"
    aput-object v3, v1, v2

    const/4 v2, 0x1
    const-string v3, "pinduoduo://com.xunmeng.pinduoduo/"
    aput-object v3, v1, v2

    const/4 v2, 0x2
    const-string v3, "pinduoduo://"
    aput-object v3, v1, v2

    const/4 v0, 0x0
    :loop
    array-length v4, v1
    if-ge v0, v4, :done

    :try_start_0
    aget-object v2, v1, v0
    invoke-static {v2}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;
    move-result-object v2

    new-instance v3, Landroid/content/Intent;
    const-string v4, "android.intent.action.VIEW"
    invoke-direct {v3, v4, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    const v4, 0x10000000
    invoke-virtual {v3, v4}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    invoke-virtual {p0, v3}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    return-void
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_next

    :catch_next
    add-int/lit8 v0, v0, 0x1
    goto :loop

    :done
    return-void
.end method
