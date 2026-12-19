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
    .locals 8

    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    # String[] deepLinks = { "pinduoduo://com.xunmeng.pinduoduo/mdkd/package",
    #                        "pinduoduo://com.xunmeng.pinduoduo/",
    #                        "pinduoduo://" }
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
    if-ge v0, v4, :fallback

    :try_start_0
    aget-object v2, v1, v0
    invoke-static {v2}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;
    move-result-object v2

    new-instance v3, Landroid/content/Intent;
    const-string v4, "android.intent.action.VIEW"
    invoke-direct {v3, v4, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    const v4, 0x10000000
    invoke-virtual {v3, v4}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    # 拉起拼多多身份码页，随即结束自己（用户看不到本 App 界面）
    invoke-virtual {p0, v3}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    invoke-virtual {p0}, Landroid/app/Activity;->finishAndRemoveTask()V
    return-void
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_next

    :catch_next
    add-int/lit8 v0, v0, 0x1
    goto :loop

    :fallback
    # 深链都失败 → 直接打开拼多多主界面
    invoke-virtual {p0}, Landroid/app/Activity;->getPackageManager()Landroid/content/pm/PackageManager;
    move-result-object v5
    const-string v6, "com.xunmeng.pinduoduo"
    invoke-virtual {v5, v6}, Landroid/content/pm/PackageManager;->getLaunchIntentForPackage(Ljava/lang/String;)Landroid/content/Intent;
    move-result-object v5

    if-eqz v5, :no_pdd

    const v6, 0x10000000
    invoke-virtual {v5, v6}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;
    invoke-virtual {p0, v5}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    invoke-virtual {p0}, Landroid/app/Activity;->finishAndRemoveTask()V
    return-void

    :no_pdd
    # 没装拼多多 → Toast 提示后直接结束（保持无界面）
    const-string v5, "未检测到拼多多，请先安装并启用拼多多"
    const/4 v6, 0x1
    invoke-static {p0, v5, v6}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;
    move-result-object v5
    invoke-virtual {v5}, Landroid/widget/Toast;->show()V

    invoke-virtual {p0}, Landroid/app/Activity;->finishAndRemoveTask()V
    return-void
.end method
