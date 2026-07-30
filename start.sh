#!/bin/bash
# SK视频 - Railway 启动脚本
# 从环境变量读取配置，生成 config.yaml，初始化数据库，启动服务

echo "========================================="
echo "  SK视频后端 - Railway 启动"
echo "========================================="

# 获取 Railway 分配的端口
RAILWAY_PORT="${PORT:-8000}"
echo "[配置] Railway PORT: $RAILWAY_PORT"

# 如果 Railway 提供了 MySQL 环境变量，则使用它们
if [ -n "$MYSQLHOST" ]; then
    echo "[配置] 使用 Railway MySQL 环境变量"
    DB_HOST="${MYSQLHOST}"
    DB_PORT="${MYSQLPORT:-3306}"
    DB_USER="${MYSQLUSER:-root}"
    DB_PASS="${MYSQLPASSWORD}"
    DB_NAME="${MYSQLDATABASE:-railway}"
else
    echo "[配置] 使用默认 MySQL 配置"
    DB_HOST="127.0.0.1"
    DB_PORT="3306"
    DB_USER="sk"
    DB_PASS="sk123456"
    DB_NAME="maccms"
fi

echo "  - 数据库主机: $DB_HOST"
echo "  - 数据库端口: $DB_PORT"
echo "  - 数据库名称: $DB_NAME"

# 生成 config.yaml
cat > /app/sk-api/config.yaml << YAML
---
  version: "202308231405"
  server: 
    type: "app"
    pm2name: "sk-api"
    install: false
    config_web: 
      show: true
      app_config_login_path: "/login"
      app_config_path: "/admin"
      forbidden_ip: ""
      reg_number_sameip: 5
      user_images: "https://img.tukuppt.com/png_preview/00/43/49/2eKYZVFchh.jpg!/fw/780\\nhttps://img.tukuppt.com/png_preview/00/43/50/csXFUbemXk.jpg!/fw/780\\nhttps://img.tukuppt.com/png_preview/00/43/54/x5FVxwNcHM.jpg!/fw/780\\nhttps://img.tukuppt.com/png_preview/00/43/54/SjslOOBIFH.jpg!/fw/780\\nhttps://img.tukuppt.com/png_preview/00/30/82/F5qOpsTIl8.jpg!/fw/780\\nhttps://img.tukuppt.com/png_preview/02/90/75/dp7tEqnK73.jpg!/fw/780\\nhttps://img.tukuppt.com/png_preview/00/47/55/W2vPHezTy3.jpg!/fw/780\\nhttps://img.tukuppt.com/png_preview/02/90/73/neyVMg3gDV.jpg!/fw/780\\nhttps://img.tukuppt.com/png_preview/00/05/54/o8gJtVf7FD.jpg!/fw/780\\nhttps://img.tukuppt.com/png_preview/00/44/89/pFNUp85gYq.jpg!/fw/780"
    http: 
      hostname: "0.0.0.0"
      port: $RAILWAY_PORT
      static: 
        development: 
          /public: "server/public"
          /assets: "src/assets"
          /build: "build"
          /dist: "dist"
        production: 
          /public: "server/public"
          /assets: "sk-api/assets"
          /dist: "dist"
    mysql: 
      port: $DB_PORT
      host: "$DB_HOST"
      user: "$DB_USER"
      password: "$DB_PASS"
      database: "$DB_NAME"
    phone: 
      type: "tencent"
      tencent: 
        secretId: "*******"
        secretKey: "*******"
        SmsSdkAppId: "*******"
        SignName: "SK软件"
        RegTemplateId: "*******"
        BindTemplateId: "*******"
      ali: 
        secretId: "*******"
        secretKey: "*******"
        SmsSdkAppId: ""
        SignName: "*******"
        RegTemplateId: "*******"
        RegTemplateName: "code"
        BindTemplateId: "*******"
        BindTemplateName: "code"
    email: 
      regexp: ""
      service: "sohu"
      user: "sk_app@sohu.com"
      pass: "********"
      host: "smtp.sohu.com"
      port: 465
      secure: true
      from: "sk_app@sohu.com"
      subject: "欢迎使用SKAPP"
      html: "<div><p>邮箱验证码：<span style=\\\"font-size:20px;color:green;\\\">\${code}</span></p><p>APP仅做学习交流使用，禁止在违反当地法律法规的情况下使用本项目，对于使用者在明知或不知当地法律法规不允许的情况下使用本项目所造成的任何违法违规行为由使用者承担，本项目不承担由此造成的任何直接、间接、特殊、偶然或结果性责任。</p><p>请尊重版权，支持正版。</p></div>"
    pre_refer_lists: 
      - 
        key: "titan.sk.com"
        refer: "{\\\"User-Agent\\\":\\\"ijkplayer/1.0\\\"}"
    json_jx_lists: 
      - 
        key: "tv.cctv.com|www.le.com|v.youku.com|v.qq.com|www.iqiyi.com|tv.sohu.com|www.m1905.com|v.pptv.com|.bilibili.com|www.mgtv.com"
        url: "http://skapp.one/jx/?url="
      - 
        key: ""
        url: "http://skapp.one/jx?url="
    json_config:
      hostname: 'http://localhost:$RAILWAY_PORT'
      show: false
      key: 'key1|key2'
      redict301: ""
      m3u8ads: ""
    redis_json_cache: 
      key: ''
      show: false
      time: 60
    api_limit:
      show: false
      type: 'memory'
      duration: 60
      max: 100
      errorMessage: 'Slow Slow Slow.'
      forbidden_time: 3600
    json_mingwei: false
    yanshi_url: ""
    sk_115_cookie_path: "down115"
    sk_115_cookie: "{\\\"Content-Type\\\": \\\"application/x-www-form-urlencoded\\\",\\\"User-Agent\\\":\\\"Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/101.0.4951.64 Safari/537.36 Edg/101.0.1210.53\\\",\\\"Cookie\\\":\\\"PHPSESSID=; UID=; CID=; SEID=\\\"}"
    appconfig:
      top_change: false
      yiqikan: 
        show: false
        need_vip: false
        invite_method: 'link'
        room_number: 8
        sync_time: 5
        ping_time: 5
        room_text: "欢迎和更多的人一起聊天看剧，请发表友善言论"
        share_text: "邀请你加入房间，房间号为:{code}"
      app_zs_yqm: ""
      app_update_config:
        show_later: false
        update_content: "增加以下功能：\\n1.优化软件；\\n2.修改bug等等"
      app_jm_api: true
      app_token_api: false
      app_token_time: 43200
      topic_show: true
      tiktok:
        show: false
        type_id: 1
        search: true
        name: "短视频"
        split_key: "["
        mode: "system"
        json_url: ""
      dark_app: false
      comment_replace_key: '.com|.net|.cn|13'
      comment_limit_number: 200
      comment_apply: false
      nickname_replace_key: ""
      type_show: false
      vip_show: true
      find_show: false
      find_name: "发现"
      find_url: ""
      app_secret_key: 'sk'
      app_secret_name: ""
      app_secret_logo: ""
      random_like_year_range: "2014-2022"
      app_show_mj: false
      app_show_mj_ios: false
      show_preview: false
      show_type_en: true
      show_download: true
      vip_download: false
      vip_cuigeng: false
      cuigeng_show: true
      liuyan_show: true
      index_menu_show: true
      index_menu_config: "4|42|21\\n榜单|/bangdanpage|\\n专题|/topiclists|\\n追剧|/collection|"
      show_vod_tag: false
      custom_text: ""
      card_key: 'card_pwd'
      palyergif: ""
      palyermarquee: ""
      palyerhighfps: false
      receive_115_email: ''
      receive_115_pc: ''
      sk_115_key: ""
      api_manage:
        show: false
        list: "http://www.test1.com|https://www.test2.com"
      cache:
        show: false
        time: 12
      redis_cache: 
        show: false
        time: 600
      tuijian:
        random_like: false
        douban_key: "aaadddcccabcd"
        banner_bili: "16/7"
        banner_time: 5000
        banner_number: 4
        hot_number: 4
        hot:
          name: "热播"
          type_id: 6
          text_show: true
          text: "11|前面填写影片id!\\n11|表单内容不能为空\\n111|如不需要可选择关闭\\n222|测试"
          sub_title: false
          img_from: 'ys'
          img_bili: '73/100'
          img_number: 3
        bangdan:
          name: '榜单'
          rules: 'vod_hits'
          number: 3
          key: 'asfasfafawfsdwfwe'
          show_pic: false
        rili:
          show: false
          name: '追剧日历'
          number: 4
      danmu:
        show: true
        type: 'md5'
        address: "https://danmu.skapp.one"
        get: "/dmku/?ac=dm&id="
        post: "/dmku/?ac=dm"
      player_config: 
        show: true
        default: "ten"
      refer_lists: 
        - 
          key: "bilivideo.com"
          refer: "{\\\"Referer\\\":\\\"https://www.bilibili.com\\\",\\\"User-Agent\\\":\\\"Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) imgotv-client/6.3.4 Chrome/69.0.3497.106 Electron/4.0.5 Safari/\\\"}"
          referAli: "{\\\"mReferrer\\\":\\\"https://www.bilibili.com\\\",\\\"mUserAgent\\\":\\\"Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) imgotv-client/6.3.4 Chrome/69.0.3497.106 Electron/4.0.5 Safari/\\\"}"
      fumi_sdk: 
        show: false
        csj_android_ids: "unionad_test|5098580|887367774|946201351|945410197|945418088"
        csj_ios_ids: "unionad_test|5098580|887367774|946201351|945410197|945418088"
        splash: false
        chaping: false
        home_banner: false
        play_banner: false
        play_reward: false
        play_reward_content: "你需要观看一条广告后才能观影"
        play_reward_time: 30
        play_download: false
        play_download_number: 3
        play_download_content: "观看一条广告可奖励3次下载"
        download_banner_1: false
        download_banner_2: false
        my_banner: false
        my_reward: false
        my_reward_number: 2
        my_reward_points: 2
        my_reward_img: ""
        banner_bili: "5/2"
        express_bili: "4/3"
        home_express: false
        play_express: false
        my_express: false
        search_express: false
        show_play_chaping: false
        play_chaping_time: 60
      app_vip_shikan:
        show: true
        timer: 6
      reg_method: "email"
      imageDefault404: ""
      play_source: "global"
      json_timeout: 6000
      banner_id: 9
      extend_vip_points: 70
      reg_points: 70
      admin_email: "******@qq.com"
      admin_connect: 
        type: "link"
        textorhref: "http://skapp.one"
      app_share_link: "http://skapp.one"
      group_id: 3
      login_necessary: false
      direct_link: ".m3u8|.mp4|.avi|.rmvb|.mov|rtmp://|.flv"
      direct_json_link: "abc.com"
      app_notice_config:
        show: true
      app_message_config: 
        show: false
        title: "上新啦"
        content: "1.上线测试<br />n2.测试上线"
      app_trans_name_jishu: false
      app_trans_name: 
        - 
          nameEn: "sk"
          name: "SK视频"
          px: 1
          player: "ten"
      app_slide_bar: 
        color: 
          show: true
          name: "换肤"
          default_index: 1
        dark: 
          show: true
          name: "暗黑模式"
        share:
          bg: "https://s4.ax1x.com/2021/12/23/T8ltmt.jpg"
          subject: "http://skapp.one"
        clear: 
          show: true
          name: "清除缓存"
        statement: 
          alert: false
          show: true
          name: "免责声明"
          title: "请仔细阅读以下声明"
          body: 
            - "1.本软件的数据来源原理是从各视频网站的公开服务器中拉取数据，经过对数据简单地筛选与合并后进行展示，因此本软件不对数据的准确性负责;"
            - "2.使用本软件的过程中可能会产生版权数据，对于这些版权数据，本软件不拥有它们的所有权，为了避免造成侵权，使用者务必在24小时内清除使用本软件的过程中所产生的版权数据; "
            - "3.本软件不提供影片资源储存也不参与录制与上传，若本软件收录内容无意侵犯了贵公司版权，请联系本作者删除;"
            - "4.本软件内使用的部分包括但不限于字体、图片等资源来源于互联网，如果出现侵权可联系本软件移除;"
            - "5.由于使用本软件产生的包括由于本协议或由于使用或无法使用本软件而引起的任何性质的任何直接、间接、特殊、偶然或结果性损害（包括但不限于因商誉损失、停工、计算机故障或故障引起的损害赔偿，或任何及所有其他商业损害或损失）由使用者负责。"
            - "若你使用了本软件，将代表你接收以上协议，请尊重版权，支持正版！"
      app_extend: 
        search_hot: "视频1,视频2,视频3"
    sessionKey: "skapp"
    sessionTimeout: 7200000
    ads: 
      adsSdk: 
        show: false
        type: "pangle"
        pangle: 
          appId: "******"
          appName: "sk"
          pangleSplash: 
            show: true
            id: "******"
          pangleReward: 
            show: true
            id: "******"
        UnionGDT: 
          appId: "******"
          pangleSplash: 
            show: true
            id: "******"
          pangleReward: 
            show: true
            id: "******"
      loading: 
        show: true
        timer: 3
      splash: 
        show: false
        timer: 6
        type: "img"
        src: "https://ss0.bdstatic.com/70cFuHSh_Q1YnxGkpoWK1HF6hhy/it/u=1276524152,1392521162&fm=26&gp=0.jpg"
        href: "http://skapp.one"
      prestrain: 
        show: false
        timer: 5
        type: "img"
        src: "https://timgsa.baidu.com/timg?image&quality=80&size=b9999_10000&sec=1594658223641&di=3382374aa3fe281c11262b8927735d73&imgtype=0&src=http%3A%2F%2Fimg.1ting.com%2Fwarehouse%2Fupload%2F202006%2F14%2F14134401272d5yXlPTSARu1pjpx.jpg"
        href: ""
      pause: 
        show: false
        type: "img"
        src: "https://timgsa.baidu.com/timg?image&quality=80&size=b9999_10000&sec=1594658223641&di=3382374aa3fe281c11262b8927735d73&imgtype=0&src=http%3A%2F%2Fimg.1ting.com%2Fwarehouse%2Fupload%2F202006%2F14%2F14134401272d5yXlPTSARu1pjpx.jpg"
        href: "http://skapp.one"
      indexbanner: 
        show: true
        type: "img"
        src: "https://s4.ax1x.com/2021/12/23/T8uhMq.png"
        href: "http://skapp.one"
        bili: "5/1"
      playbanner: 
        show: true
        type: "img"
        src: "https://s4.ax1x.com/2021/12/23/T8uhMq.png"
        href: "http://skapp.one"
        bili: "5/1"
      banner: 
        show: false
        bannerlist: 
          - 
            vod_name: "黄金广告位1"
            vod_pic_slide: "https://timgsa.baidu.com/timg?image&quality=80&size=b9999_10000&sec=1594658223641&di=3382374aa3fe281c11262b8927735d73&imgtype=0&src=http%3A%2F%2Fimg.1ting.com%2Fwarehouse%2Fupload%2F202006%2F14%2F14134401272d5yXlPTSARu1pjpx.jpg"
            vod_sub: "ads"
            vod_play_url: "https://skapp.one"
          - 
            vod_name: "黄金广告位2"
            vod_pic_slide: "https://timgsa.baidu.com/timg?image&quality=80&size=b9999_10000&sec=1594658223641&di=3382374aa3fe281c11262b8927735d73&imgtype=0&src=http%3A%2F%2Fimg.1ting.com%2Fwarehouse%2Fupload%2F202006%2F14%2F14134401272d5yXlPTSARu1pjpx.jpg"
            vod_sub: "ads"
            vod_play_url: "https://skapp.one"
    imageView: 
      exist: false
      path: "?imageView2/1/w/200/h/273/q/85"
      scheme: "https://"
    imageUpload: 
      key: "upload/"
      prefix: "http://cms.skapp.one/"
  client: 
    title: "SKAPP"
    skurl: "http://skapp.one"
    skdocurl: "http://doc.skapp.one"
    lightColor: "#0693E3"
YAML

echo "[配置] config.yaml 已生成"

# 更新 patch.js 中的 SK_BASE 为当前服务器地址
if [ -n "$RAILWAY_PUBLIC_DOMAIN" ]; then
    echo "[配置] 检测到 Railway 域名: $RAILWAY_PUBLIC_DOMAIN"
    node -e "
    const fs = require('fs');
    try {
      let patch = fs.readFileSync('/app/patch.js', 'utf8');
      patch = patch.replace(/SK_BASE\s*=\s*'[^']*'/, \"SK_BASE = 'https://$RAILWAY_PUBLIC_DOMAIN'\");
      fs.writeFileSync('/app/patch.js', patch);
      console.log('[patch.js] 已更新 SK_BASE');
    } catch(e) {
      console.log('[patch.js] 更新失败:', e.message);
    }
    "
fi

# 初始化数据库（后台运行，不阻塞启动）
echo "[数据库] 后台初始化数据库..."
node /app/init-db.js &
echo "[数据库] 初始化任务已提交后台"

# 启动服务（通过 wrapper，确保健康检查通过）
echo "[启动] 启动 SK 视频后端服务 (通过 wrapper)..."
echo "  PORT: $RAILWAY_PORT"
echo "  node /app/wrapper.js"
echo "========================================="

exec node /app/wrapper.js