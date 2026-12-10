# ui.R
# Final Silviculture Research interface with Site Search
# Use with global_final.r and server_final.r

footer_links <- tags$footer(
  class = "bc-footer",
  tags$div(
    class = "bc-footer-inner",
    tags$div("© 2026 Government of British Columbia", class = "bc-footer-copyright"),
    tags$nav(
      class = "bc-footer-links",
      tags$a(href = "https://www2.gov.bc.ca/gov/content/home", "Home"),
      tags$a(href = "https://www2.gov.bc.ca/gov/content/home/disclaimer", "Disclaimer"),
      tags$a(href = "https://www2.gov.bc.ca/gov/content/home/privacy", "Privacy"),
      tags$a(href = "https://www2.gov.bc.ca/gov/content/home/accessibility", "Accessibility"),
      tags$a(href = "https://www2.gov.bc.ca/gov/content/home/copyright", "Copyright"),
      tags$a(href = "https://www2.gov.bc.ca/StaticWebResources/static/gov3/html/contact-us.html", "Contact")
    )
  )
)

css <- paste(
  "html, body { min-height: 100%; background: #f6f4ee; }",
  "body, .content-wrapper, .main-sidebar, .main-header { font-family: 'DM Sans', Arial, Helvetica, sans-serif; }",
  ".theme-title, .site-search-title, .welcome-page h2, .home-copy h2, .site-detail-card h1 { font-family: 'Source Serif 4', Georgia, 'Times New Roman', serif; }",
  ".skin-black .main-header .navbar { background: #ffffff; border-bottom: 1px solid #dce4df; box-shadow: none; }",
  ".skin-black .main-header .logo { background: #ffffff; color: #0d2a24; border-bottom: 1px solid #dce4df; font-weight: 700; text-align: left; padding-left: 24px; }",
  ".brand-title { font-size: 17px; }",
  ".skin-black .main-header .navbar .sidebar-toggle, .skin-black .main-header .navbar .nav > li > a { color: #20634f; }",
  ".skin-black .main-header .navbar .sidebar-toggle:hover, .skin-black .main-header .navbar .nav > li > a:hover { background: #e7f0eb; color: #0d2a24; }",
  ".skin-black .main-sidebar { background: #0d2a24; }",
  ".sidebar-identity { display: flex; align-items: center; gap: 12px; padding: 26px 22px 20px; color: #ffffff; }",
  ".sidebar-mark { display: inline-flex; align-items: center; justify-content: center; width: 38px; height: 38px; border-radius: 10px; background: #79a867; color: #0d2a24; font-size: 18px; }",
  ".sidebar-kicker { color: #b4cfc1; font-size: 10px; font-weight: 700; letter-spacing: 1px; text-transform: uppercase; }",
  ".sidebar-title { margin-top: 3px; font-size: 14px; font-weight: 700; }",
  ".skin-black .sidebar-menu > li > a { color: #d9e7de; border-left: 3px solid transparent; padding: 12px 20px; }",
  ".skin-black .sidebar-menu > li:hover > a, .skin-black .sidebar-menu > li.active > a { background: rgba(255,255,255,.08); color: #ffffff; border-left-color: #79a867; }",
  ".skin-black .sidebar-menu .treeview-menu { background: rgba(0,0,0,.16); }",
  ".skin-black .sidebar-menu .treeview-menu > li > a { color: #b9cec0; padding: 9px 15px 9px 43px; }",
  ".skin-black .sidebar-menu .treeview-menu > li.active > a, .skin-black .sidebar-menu .treeview-menu > li > a:hover { color: #ffffff; }",
  ".content-wrapper, .right-side { background: #f6f4ee; min-height: calc(100vh - 50px); padding-bottom: 72px; }",
  ".content { padding: 34px; max-width: 1440px; margin: 0 auto; }",
  ".theme-page, .site-search-page { max-width: 1120px; margin: 0 auto; }",
  ".theme-header, .site-search-header { display: flex; align-items: flex-end; justify-content: space-between; gap: 20px; padding: 6px 0 24px; }",
  ".theme-title, .site-search-title, .welcome-page h2 { margin: 0; color: #0d2a24; font-family: Georgia, 'Times New Roman', serif; font-size: 42px; font-weight: 700; letter-spacing: -.7px; line-height: 1.12; }",
  ".updated-line { display: inline-flex; align-items: center; gap: 7px; color: #20634f; background: #e7f0eb; border-radius: 999px; padding: 8px 12px; font-size: 12px; font-weight: 700; white-space: nowrap; }",
  ".updated-line .fa { color: #79a867; }",
  ".theme-banner { width: 100%; margin: 0 0 24px; overflow: hidden; border-radius: 14px; background: #0d2a24; box-shadow: 0 10px 24px rgba(18,48,40,.12); }",
  ".silviculture-banner { display: block; width: 100%; height: auto; max-width: 100%; }",
  ".description-card, .project-card, .site-filter-card, .site-map-card { background: #ffffff; border: 1px solid #dce4df; border-radius: 14px; box-shadow: 0 2px 10px rgba(21,49,41,.05); }",
  ".description-card { margin-bottom: 24px; padding: 28px 32px; border-left: 5px solid #79a867; }",
  ".theme-description { margin: 0 0 14px; color: #37453e; font-size: 16px; line-height: 1.75; }",
  ".theme-description:last-child { margin-bottom: 0; }",
  ".project-card { overflow: hidden; }",
  ".project-card-header { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 22px 28px; border-bottom: 1px solid #dce4df; }",
  ".project-card-header h2 { margin: 0; color: #0d2a24; font-family: Georgia, 'Times New Roman', serif; font-size: 25px; font-weight: 700; }",
  ".project-count { color: #20634f; background: #e7f0eb; border-radius: 999px; padding: 7px 11px; font-size: 12px; font-weight: 700; }",
  ".project-table { padding: 8px 18px 18px; overflow-x: auto; }",
  ".no-projects { display: flex; align-items: center; gap: 10px; margin: 12px; padding: 18px; color: #52635a; background: #f8faf8; border: 1px dashed #ccd9d0; border-radius: 10px; }",
  "table.dataTable { border-collapse: collapse !important; margin-top: 0 !important; }",
  "table.dataTable thead th { color: #64706a; background: #f7faf8; border-bottom: 1px solid #dce4df !important; font-size: 11px; font-weight: 700; letter-spacing: .45px; text-align: left !important; text-transform: uppercase; white-space: nowrap; }",
  "table.dataTable tbody td { color: #324039; border-top: 1px solid #edf1ee !important; padding: 13px 10px !important; text-align: left !important; vertical-align: top; }",
  "table.dataTable.hover tbody tr:hover, table.dataTable.display tbody tr:hover { background: #f1f7f2 !important; }",
  ".dataTables_info { color: #64706a !important; font-size: 12px; padding: 12px 3px 0 !important; }",
  ".home-layout { display: grid; grid-template-columns: minmax(360px, 1fr) minmax(320px, .9fr); align-items: start; gap: 64px; max-width: 1120px; margin: 0 auto; padding: 34px 20px 35px; }",
  ".home-copy { max-width: 590px; }",
  ".home-copy h2 { margin: 0 0 18px; color: #0d2a24; font-family: Georgia, 'Times New Roman', serif; font-size: 42px; font-weight: 700; letter-spacing: -.7px; line-height: 1.12; }",
  ".home-copy .home-section-title { margin-top: 34px; }",
  ".home-copy .welcome-text { max-width: 560px; margin: 0 0 16px; color: #64706a; font-size: 17px; line-height: 1.65; }",
  ".home-visual { display: flex; align-items: center; justify-content: center; min-height: 520px; overflow: hidden; border: 1px solid #dce4df; border-radius: 20px; background: #edf3ee; box-shadow: 0 12px 28px rgba(18,48,40,.08); }",
  ".bc-research-art { display: block; width: 100%; height: 100%; min-height: 520px; object-fit: cover; object-position: center; }",
  ".site-search-intro { max-width: 700px; margin: 9px 0 0; color: #64706a; font-size: 16px; line-height: 1.6; }",
  ".site-filter-card { margin-bottom: 20px; padding: 20px 24px 8px; }",
  ".site-filter-grid { display: grid; grid-template-columns: 1fr 1fr 1.35fr; gap: 16px; }",
  ".site-filter-card .form-group { margin-bottom: 12px; }",
  ".site-filter-card label { color: #20634f; font-size: 12px; font-weight: 700; letter-spacing: .3px; text-transform: uppercase; }",
  ".site-filter-card .form-control { height: 38px; border: 1px solid #cbd9d1; border-radius: 8px; box-shadow: none; }",
  ".site-map-card { overflow: hidden; }",
  ".site-map-card .leaflet { border-radius: 14px; }",
  ".site-count-control { padding: 8px 11px; color: #0d2a24; background: rgba(255,255,255,.95); border: 1px solid #dce4df; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,.10); font-size: 12px; }",
  ".site-popup { min-width: 210px; color: #324039; font-family: Arial, Helvetica, sans-serif; font-size: 12px; line-height: 1.45; }",
  ".site-popup strong { display: block; color: #0d2a24; font-size: 14px; }",
  ".site-popup-id { margin-bottom: 4px; color: #20634f; font-size: 10px; font-weight: 700; letter-spacing: .7px; }",
  ".site-popup-title { margin: 5px 0 7px; color: #52635a; }",
  ".site-popup hr { margin: 7px 0; border: 0; border-top: 1px solid #dce4df; }",
  ".bc-footer { position: fixed; left: 300px; right: 0; bottom: 0; z-index: 1000; min-height: 56px; box-sizing: border-box; background: linear-gradient(90deg, #0d2a24 0%, #174c3d 42%, #003366 100%); border-top: 3px solid #fcba19; box-shadow: 0 -2px 10px rgba(0,0,0,.10); }",
  ".bc-footer-inner { display: flex; align-items: center; justify-content: space-between; gap: 20px; max-width: 1440px; min-height: 53px; margin: 0 auto; padding: 0 34px; box-sizing: border-box; }",
  ".bc-footer-copyright { color: #ffffff; font-size: 12px; font-weight: 600; white-space: nowrap; }",
  ".bc-footer-links { display: flex; align-items: center; flex-wrap: wrap; justify-content: flex-end; }",
  ".bc-footer-links a { color: #ffffff; font-size: 12px; line-height: 1; padding: 0 10px; text-decoration: none; border-right: 1px solid #4b5e7e; }",
  ".bc-footer-links a:last-child { border-right: 0; }",
  ".bc-footer-links a:hover, .bc-footer-links a:focus { color: #fcba19; text-decoration: underline; outline: none; }",
  "@media (max-width: 900px) { .home-layout { grid-template-columns: 1fr; gap: 28px; padding-top: 35px; } .home-visual { min-height: 360px; } .bc-research-art { min-height: 360px; } .site-filter-grid { grid-template-columns: 1fr; gap: 0; } }",
  "@media (max-width: 767px) { .content-wrapper, .right-side { padding-bottom: 110px; } .content { padding: 22px 16px; } .theme-header, .site-search-header { align-items: flex-start; flex-direction: column; } .theme-title, .site-search-title, .home-copy h2 { font-size: 34px; } .description-card { padding: 22px; } .project-card-header { padding: 19px 20px; } .project-table { padding: 8px 10px 14px; } .bc-footer { left: 0; min-height: 96px; } .bc-footer-inner { flex-direction: column; justify-content: center; gap: 9px; padding: 12px 16px; } .bc-footer-links { justify-content: center; } .bc-footer-links a { margin: 3px 0; } }",
  ".site-popup-thumbnail { display: block; width: 100%; max-width: 280px; height: 150px; margin: 10px 0 8px; object-fit: cover; border: 1px solid #dce4df; border-radius: 8px; background: #edf3ee; }",
  ".site-detail-link { display: inline-flex; align-items: center; gap: 6px; margin-top: 12px; color: #ffffff !important; background: #20634f; border-radius: 7px; padding: 8px 10px; font-size: 12px; font-weight: 700; text-decoration: none !important; }",
  ".site-detail-link:hover, .site-detail-link:focus { color: #ffffff !important; background: #0d2a24; text-decoration: none !important; outline: none; }",
  ".overview-detail-panel .site-detail-page { max-width: none; margin: 0; padding: 0; }",
  ".overview-detail-panel .site-detail-card { box-sizing: border-box; width: 100%; max-width: none; min-height: 100%; margin: 0; }",
  ".site-detail-card { overflow: hidden; max-width: 960px; margin: 0 auto; padding: 42px 48px; background: #ffffff; border: 1px solid #dce4df; border-radius: 18px; box-shadow: 0 8px 24px rgba(18,48,40,.08); }",
  ".site-detail-card img { display: block; width: 62%; max-width: 560px; height: 260px; margin: 20px 0 28px; object-fit: cover; object-position: center; border-radius: 12px; box-shadow: 0 8px 20px rgba(13,42,36,.12); }",
  ".site-detail-card table { width: 100%; max-width: 720px; margin: 20px 0 30px; overflow: hidden; border: 1px solid #d7e2da; border-collapse: separate; border-spacing: 0; border-radius: 12px; background: #ffffff; box-shadow: 0 4px 12px rgba(18,48,40,.06); }",
  ".site-detail-card thead th { padding: 12px 16px; color: #ffffff; background: #174c3d; border: 0; font-size: 11px; font-weight: 700; letter-spacing: .65px; text-align: left; text-transform: uppercase; }",
  ".site-detail-card tbody td { padding: 12px 16px; color: #37453e; border: 0; border-bottom: 1px solid #e5ece7; font-size: 14px; line-height: 1.45; vertical-align: middle; }",
  ".site-detail-card tbody tr:nth-child(even) td { background: #f7faf8; }",
  ".site-detail-card tbody tr:hover td { background: #edf5ef; }",
  ".site-detail-card tbody tr:last-child td { border-bottom: 0; }",
  ".site-detail-header { margin-bottom: 28px; padding-bottom: 24px; border-bottom: 1px solid #dce4df; }",
  ".site-detail-kicker { margin-bottom: 9px; color: #20634f; font-size: 11px; font-weight: 700; letter-spacing: 1px; text-transform: uppercase; }",
  ".site-detail-card h1 { margin: 0; color: #0d2a24; font-family: Georgia, 'Times New Roman', serif; font-size: 44px; font-weight: 700; letter-spacing: -.6px; line-height: 1.12; }",
  ".site-detail-subtitle { max-width: 760px; margin: 12px 0 0; color: #64706a; font-size: 19px; font-weight: 400; line-height: 1.55; }",
  ".site-detail-hero { display: block; width: 100%; max-height: 420px; margin: 0 0 32px; object-fit: cover; border-radius: 12px; box-shadow: 0 8px 20px rgba(13,42,36,.12); }",
  ".site-detail-section { max-width: 850px; margin: 32px 0; }",
  ".site-detail-section h2 { margin: 0 0 13px; padding: 0; color: #0d2a24; border: 0; font-family: Georgia, 'Times New Roman', serif; font-size: 24px; font-weight: 700; line-height: 1.25; }",
  ".site-detail-section p { max-width: none; margin: 0 0 16px; color: #45544d; font-size: 16px; line-height: 1.75; }",
  ".site-detail-section ul { margin: 0; padding-left: 22px; color: #45544d; }",
  ".site-detail-section li { margin: 8px 0; font-size: 16px; line-height: 1.6; }",
  ".site-detail-meta { overflow: hidden; width: 100%; max-width: 720px; margin: 0; border: 1px solid #dce4df; border-radius: 10px; }",
  ".site-detail-meta div { display: grid; grid-template-columns: 190px 1fr; border-bottom: 1px solid #e8eeea; }",
  ".site-detail-meta div:last-child { border-bottom: 0; }",
  ".site-detail-meta dt { padding: 11px 14px; color: #20634f; background: #edf4ef; font-size: 11px; font-weight: 700; letter-spacing: .35px; text-transform: uppercase; }",
  ".site-detail-meta dd { margin: 0; padding: 11px 14px; color: #37453e; font-size: 15px; line-height: 1.45; }",
  ".site-detail-links { list-style: none; margin: 0 !important; padding: 0 !important; }",
  ".site-detail-links li { margin: 7px 0; }",
  ".site-detail-links a { color: #20634f; font-weight: 700; text-decoration: none; }",
  ".site-detail-links a:hover, .site-detail-links a:focus { color: #0d2a24; text-decoration: underline; }",
  ".site-detail-empty { max-width: 760px; margin: 34px auto; padding: 32px; color: #52635a; background: #ffffff; border: 1px dashed #b9cec0; border-radius: 14px; }",
  "@media (max-width: 767px) { .site-detail-page { padding: 22px 0; } .site-detail-card { padding: 26px 22px; } .site-detail-card h1 { font-size: 34px; } .site-detail-card h2 { font-size: 17px; } .site-detail-card img { width: 100%; max-width: none; height: 210px; } }",
  ".timeline { margin: 8px 0 0; }",
  ".timeline:before { background: #c8d9d0; }",
  ".timeline-item { margin-bottom: 22px; }",
  ".timeline-item > .timeline-item-icon { box-shadow: 0 0 0 4px #f7faf8; }",
  ".timeline-item > .timeline-item-info { border-radius: 10px; border: 1px solid #dce7e0; box-shadow: 0 3px 10px rgba(18,48,40,.06); }",
  ".timeline-item > .timeline-item-info > .time { color: #718077; font-size: 12px; font-weight: 600; }",
  ".timeline-item > .timeline-item-info > .timeline-item-title { color: #174c3d; font-weight: 700; }",
  ".timeline-event-body { padding-top: 6px; }",
  ".timeline-event-body p { margin: 8px 0 0; color: #627168; font-size: 13px; line-height: 1.5; }",
  ".timeline-event-type { display: inline-block; padding: 3px 8px; border-radius: 999px; font-size: 10px; font-weight: 700; letter-spacing: .35px; text-transform: uppercase; }",
  ".timeline-event-type.establishment { color: #17633b; background: #e7f5eb; }",
  ".timeline-event-type.treatment { color: #9a5b00; background: #fff2db; }",
  ".timeline-event-type.measurement { color: #155a91; background: #e7f2fb; }",
  ".timeline-empty { padding: 30px 18px; color: #6b7a72; text-align: center; background: #f7faf8; border: 1px dashed #c6d7cd; border-radius: 10px; }",
  ".overview-page { padding: 8px 2px 28px; }",
  ".overview-detail-panel { width: 100%; }",
  ".overview-detail-panel .site-detail-card { width: 100%; max-width: none; margin: 0; box-sizing: border-box; }",
  ".overview-timeline-panel { box-sizing: border-box; min-height: 460px; margin: 0; padding: 22px 20px; background: #ffffff; border: 1px solid #dce7e0; border-radius: 16px; box-shadow: 0 8px 24px rgba(18,48,40,.08); }",
  "@media (max-width: 991px) { .overview-timeline-panel { margin-top: 18px; } }",
  "@media (max-width: 991px) { .overview-row { display: block; } .overview-column { display: block; } .overview-timeline-column { margin-top: 18px; } }",
  ".selected-site-bar { display: flex; align-items: center; height: 46px; box-sizing: border-box; gap: 9px; margin: 0 0 14px; padding: 9px 14px; color: #174c3d; background: #edf5ef; border: 1px solid #d6e5da; border-radius: 10px; }",
  ".selected-site-bar-empty { color: #6b7a72; background: #f7faf8; border-style: dashed; }",
  ".selected-site-id { display: inline-flex; align-items: center; height: 22px; padding: 0 8px; color: #ffffff; background: #174c3d; border-radius: 999px; font-size: 11px; font-weight: 700; letter-spacing: .45px; white-space: nowrap; }",
  ".selected-site-name { overflow: hidden; font-size: 13px; font-weight: 650; text-overflow: ellipsis; white-space: nowrap; }",
  ".trial-timeline-year-group { position: relative; padding: 0 0 20px 0; }",
  ".trial-timeline-year-group:last-child { padding-bottom: 0; }",
  ".trial-timeline-year { display: inline-flex; align-items: center; min-width: 52px; margin: 0 0 10px 0; padding: 4px 9px; color: #ffffff; background: #174c3d; border-radius: 999px; font-size: 11px; font-weight: 750; letter-spacing: .45px; }",
  ".trial-timeline-events { position: relative; margin-left: 10px; padding: 0 0 0 21px; border-left: 2px solid #d4e2d9; }",
  ".trial-timeline-event:last-child { margin-bottom: 0; }",
  ".trial-timeline-events { position: relative; margin-left: 14px; padding: 0 0 0 27px; border-left: 2px solid #c8dcd0; }",
  ".trial-timeline-icon { position: absolute; left: -40px; top: 0; display: flex; align-items: center; justify-content: center; width: 28px; height: 28px; color: #ffffff; border: 3px solid #ffffff; border-radius: 50%; box-shadow: 0 0 0 1px rgba(18,48,40,.12), 0 2px 5px rgba(18,48,40,.12); font-size: 12px; }",
  ".timeline-icon-green { background: #3d8a5a; }",
  ".timeline-icon-orange { background: #d88920; }",
  ".timeline-icon-blue { background: #347cba; }",
  ".timeline-icon-gray { background: #84918a; }",
  ".trial-timeline-content { width: 100%; padding: 10px 11px; background: #f8fbf9; border: 1px solid #e0eae4; border-radius: 9px; }",
  ".trial-timeline-event-header { display: flex; align-items: flex-start; justify-content: space-between; gap: 8px; }",
  ".trial-timeline-event-header h3 { margin: 0; color: #174c3d; font-size: 13px; font-weight: 700; line-height: 1.35; }",
  ".trial-timeline-description { margin: 6px 0 0; color: #607067; font-size: 12px; line-height: 1.48; }",
  ".timeline-event-type { display: inline-block; flex: 0 0 auto; padding: 3px 6px; border-radius: 999px; font-size: 8px; font-weight: 750; letter-spacing: .3px; line-height: 1.15; text-transform: uppercase; white-space: nowrap; }",
  ".timeline-event-type-establishment { color: #17633b; background: #e4f3e8; }",
  ".timeline-event-type-treatment { color: #985c00; background: #fff0d7; }",
  ".timeline-event-type-measurement { color: #155a91; background: #e5f1fb; }",
  ".timeline-empty { padding: 30px 14px; color: #6b7a72; text-align: center; background: #f7faf8; border: 1px dashed #c6d7cd; border-radius: 10px; font-size: 13px; line-height: 1.5; }",
  "@media (max-width: 991px) { .overview-timeline-panel { margin-top: 18px; } }",
  "@media (max-width: 575px) { .trial-timeline-event-header { display: block; } .timeline-event-type { margin-top: 6px; } }",
  ".growth-page { padding: 4px 2px 30px; }",
  ".growth-page-heading { margin: 4px 0 20px; }",
  ".growth-page-heading h1 { margin: 0; color: #173f33; font-family: Georgia, 'Times New Roman', serif; font-size: 33px; font-weight: 700; }",
  ".growth-page-heading p { max-width: 760px; margin: 7px 0 0; color: #66766d; font-size: 14px; line-height: 1.55; }",
  ".growth-filter-card { min-height: 545px; padding: 20px 18px; background: #ffffff; border: 1px solid #dce7e0; border-radius: 14px; box-shadow: 0 6px 18px rgba(18,48,40,.07); }",
  ".growth-filter-card h3 { margin: 0 0 18px; color: #174c3d; font-size: 16px; font-weight: 750; }",
  ".growth-filter-card .form-group { margin-bottom: 15px; }",
  ".growth-filter-card label { margin-bottom: 6px; color: #4d5e54; font-size: 12px; font-weight: 700; }",
  ".growth-filter-card .form-control { height: 36px; border-color: #cfddd4; border-radius: 8px; box-shadow: none; font-size: 12px; }",
  ".growth-filter-card .selectize-control.multi .selectize-input { min-height: 36px; border-color: #cfddd4; border-radius: 8px; box-shadow: none; font-size: 12px; }",
  ".growth-filter-card hr { margin: 20px 0 15px; border-color: #e2ebe5; }",
  ".growth-note { margin: 0; color: #728178; font-size: 12px; line-height: 1.55; }",
  ".growth-clear-button { margin-top: 2px; color: #315f4c; background: #eef5f0; border: 1px solid #cfe0d5; border-radius: 8px; font-size: 12px; font-weight: 650; }",
  ".growth-clear-button:hover, .growth-clear-button:focus { color: #ffffff; background: #2c6b50; border-color: #2c6b50; }",
  ".growth-kpi-card { display: flex; align-items: center; min-height: 94px; margin: 0 0 18px; padding: 18px; background: #ffffff; border: 1px solid #dce7e0; border-radius: 14px; box-shadow: 0 5px 15px rgba(18,48,40,.06); }",
  ".growth-kpi-icon { display: flex; align-items: center; justify-content: center; flex: 0 0 43px; width: 43px; height: 43px; margin-right: 13px; color: #ffffff; border-radius: 12px; font-size: 17px; }",
  ".growth-kpi-icon-green { background: #397858; }",
  ".growth-kpi-icon-blue { background: #347b9a; }",
  ".growth-kpi-icon-orange { background: #c98225; }",
  ".growth-kpi-text { display: flex; flex-direction: column; }",
  ".growth-kpi-value { color: #173f33; font-size: 25px; font-weight: 780; line-height: 1.08; }",
  ".growth-kpi-label { margin-top: 5px; color: #718077; font-size: 10px; font-weight: 650; letter-spacing: .25px; text-transform: uppercase; }",
  ".growth-card { margin: 0 0 18px; padding: 20px; background: #ffffff; border: 1px solid #dce7e0; border-radius: 14px; box-shadow: 0 5px 15px rgba(18,48,40,.06); }",
  ".growth-card-header { display: flex; align-items: flex-start; justify-content: space-between; gap: 12px; margin: 0 0 16px; }",
  ".growth-card-header h2 { margin: 0; color: #174c3d; font-size: 18px; font-weight: 750; }",
  ".growth-card-header p { margin: 4px 0 0; color: #718077; font-size: 12px; line-height: 1.45; }",
  ".growth-status-pill { flex: 0 0 auto; padding: 5px 9px; color: #356d52; background: #ecf5ee; border: 1px solid #d2e5d8; border-radius: 999px; font-size: 11px; white-space: nowrap; }",
  ".growth-status-pill strong { margin-right: 3px; font-size: 13px; }",
  ".growth-table-card { padding-bottom: 14px; }",
  ".growth-datatable { border-bottom: 0 !important; }",
  ".growth-datatable thead th { padding: 10px 9px !important; color: #ffffff; background: #174c3d; border-bottom: 0 !important; font-size: 10px; font-weight: 700; letter-spacing: .3px; text-transform: uppercase; }",
  ".growth-datatable tbody td { padding: 10px 9px !important; color: #3e5047; border-color: #e7eee9 !important; font-size: 12px; vertical-align: middle; }",
  ".growth-datatable tbody tr:hover { background: #edf6ef !important; }",
  ".growth-table-card .dataTables_filter input { min-width: 220px; margin-left: 0; padding: 6px 9px; border: 1px solid #cfddd4; border-radius: 8px; font-size: 12px; }",
  ".growth-table-card .dataTables_info { padding-top: 12px; color: #718077; font-size: 11px; }",
  ".growth-table-card .pagination > li > a { color: #2f694f; border-color: #d5e2da; font-size: 11px; }",
  ".growth-table-card .pagination > .active > a { color: #ffffff; background: #2f694f; border-color: #2f694f; }",
  ".growth-status-empty { color: #6b7a72; background: #f5f7f5; border-color: #dbe4de; }",
  ".growth-trajectory-card, .growth-treatment-card { min-height: 468px; }",
  "@media (max-width: 991px) { .growth-trajectory-card, .growth-treatment-card { min-height: auto; } }",
  "@media (max-width: 991px) { .growth-filter-card { min-height: auto; margin-bottom: 18px; } }",
  sep = "\n"
)

tagList(
  shinydashboard::dashboardPage(title = "LTST",
                                skin = "black",
                                dashboardHeader(
                                  title = tags$span("Silviculture Research Portal", class = "brand-title"),
                                  titleWidth = 300,
                                  tags$li(class = "dropdown", tags$a(icon("circle-info"), href = "#", title = "Silviculture research portal"))
                                ),
                                dashboardSidebar(
                                  width = 300,
                                  tags$div(
                                    class = "sidebar-identity",
                                    tags$div(class = "sidebar-mark", icon("tree")),
                                    tags$div(tags$div("Ministry of Forests", class = "sidebar-kicker"), tags$div("British Columbia", class = "sidebar-title"))
                                  ),
                                  sidebarMenu(
                                    id = "tabs",
                                    menuItem("Home", tabName = "Home", icon = icon("house")),
                                    menuItem(
                                      "Research themes", icon = icon("lightbulb"), startExpanded = FALSE,
                                      menuSubItem("Planting density", tabName = "subitem1"),
                                      menuSubItem("Pre-commercial thinning", tabName = "subitem2"),
                                      menuSubItem("Fertilization", tabName = "subitem3"),
                                      menuSubItem("Pruning", tabName = "subitem4"),
                                      menuSubItem("Commercial thinning", tabName = "subitem5"),
                                      menuSubItem("Broadleaves & mixedwood", tabName = "subitem6"),
                                      menuSubItem("Silvicultural systems", tabName = "subitem7")
                                    ),
                                    menuItem("Site Search", tabName = "site_search", icon = icon("magnifying-glass")),
                                    menuItem("Overview", tabName = "Overview", icon = icon("clipboard-list")),
                                    menuItem("Summary", tabName = "Summary", icon = icon("chart-bar"))
                                  )
                                ),
                                dashboardBody(
                                  tags$head(
                                    tags$link(rel = "stylesheet", href = "https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Source+Serif+4:opsz,wght@8..60,600;8..60,700&display=swap"),
                                    tags$style(HTML(css)),
                                    tags$script(HTML("$(document).on('change', '#site_keyword_filter', function() {var selectize = $(this)[0].selectize;if (!selectize) {return;} var value = selectize.getValue();if (!Array.isArray(value)) {value = value ? [value] : [];}if (value.length > 1 && value.indexOf('All') !== -1) {selectize.setValue(value.filter(function(x) {return x !== 'All';}), true);}});")),
                                    tags$script(HTML("$(document).on('click', '.site-detail-link', function(e) {e.preventDefault(); Shiny.setInputValue('selected_ep_key', $(this).data('ep-key'), {priority: 'event'});}); "))
                                  ),
                                  tabItems(
                                    tabItem(
                                      tabName = "Home",
                                      div(
                                        class = "home-layout",
                                        div(
                                          class = "home-copy",
                                          h2("Silviculture research"),
                                          p("Silviculture is broadly defined as the art and science of growing and caring for forests to achieve a variety of goals. Silviculture practices and policy are informed by applied research, which has been conducted in British Columbia since 1928.", class = "welcome-text"),
                                          h2("Experimental projects", class = "home-section-title"),
                                          p("In silviculture research, experimental projects can start with the initiation of a new forest, be focused on interventions during stand development, and continue toward mature-forest management.", class = "welcome-text"),
                                          p("Silvicultural systems research takes a broader perspective by investigating stand development pathways, forest interventions, and harvesting methods over long-term experimental sites.", class = "welcome-text")
                                        ),
                                        div(
                                          class = "home-visual",
                                          tags$img(src = "generated-image.png", class = "bc-research-art", alt = "British Columbia silviculture research illustration")
                                        )
                                      )
                                    ),
                                    tabItem(tabName = "subitem1", uiOutput("theme_page_subitem1")),
                                    tabItem(tabName = "subitem2", uiOutput("theme_page_subitem2")),
                                    tabItem(tabName = "subitem3", uiOutput("theme_page_subitem3")),
                                    tabItem(tabName = "subitem4", uiOutput("theme_page_subitem4")),
                                    tabItem(tabName = "subitem5", uiOutput("theme_page_subitem5")),
                                    tabItem(tabName = "subitem6", uiOutput("theme_page_subitem6")),
                                    tabItem(tabName = "subitem7", uiOutput("theme_page_subitem7")),
                                    tabItem(
                                      tabName = "site_search",
                                      div(
                                        class = "site-search-page",
                                        div(
                                          class = "site-search-header",
                                          div(
                                            h1("Site search", class = "site-search-title"),
                                            p("Filter experimental-project locations by natural resource region, BEC zone, or a project keyword. Select a map marker to view site details.", class = "site-search-intro")
                                          )
                                        ),
                                        div(
                                          class = "site-filter-card",
                                          
                                          div(
                                            class = "site-filter-grid",
                                            
                                            selectInput(
                                              inputId = "site_region_filter",
                                              label = "Natural resource region",
                                              choices = site_region_choices,
                                              selected = "All"
                                            ),
                                            
                                            selectInput(
                                              inputId = "site_bec_filter",
                                              label = "BEC zone",
                                              choices = site_bec_choices,
                                              selected = "All"
                                            ),
                                            
                                            selectInput(
                                              inputId = "site_keyword_filter",
                                              label = "Keyword",
                                              choices = site_keyword_choices,
                                              selected = "All",
                                              multiple = TRUE,
                                              selectize = TRUE
                                            )
                                          )
                                        ),
                                        div(class = "site-map-card", leafletOutput("site_map", height = "620px"))
                                      )
                                    ),
                                    tabItem(
                                      tabName = "Overview",
                                      
                                      div(
                                        class = "overview-page",
                                        
                                        fluidRow(
                                          class = "overview-row",
                                          
                                          column(
                                            width = 8,
                                            class = "overview-column overview-detail-column",
                                            
                                            div(
                                              class = "overview-detail-panel",
                                              uiOutput("site_detail_page")
                                            )
                                          ),
                                          
                                          column(
                                            width = 4,
                                            class = "overview-column overview-timeline-column",
                                            
                                            div(
                                              class = "overview-timeline-panel",
                                              
                                              div(
                                                class = "overview-panel-heading",
                                                
                                                div(
                                                  class = "overview-panel-heading-icon",
                                                  icon("clock-rotate-left", verify_fa = FALSE)
                                                ),
                                                
                                                div(
                                                  h2("Trial timeline"),
                                                  p("Establishment, treatments, and monitoring events")
                                                )
                                              ),
                                              
                                              uiOutput("trial_timeline")
                                            )
                                          )
                                        )
                                      )
                                      ),
                                    
                                    tabItem(
                                      tabName = "Summary",
                                      
                                      div(
                                        class = "growth-page",
                                        
                                        # Site Search / Overview와 같은 selected_ep_key()를 보여 주는 헤더
                                        uiOutput("selected_site_header"),
                                        
                                        div(
                                          class = "growth-page-heading",
                                          h1("Tree growth results"),
                                          p(
                                            "Explore height, diameter, volume, annual ring width, and survival ",
                                            "measurements for the site selected in Site Search."
                                          )
                                        ),
                                        
                                        fluidRow(
                                          column(
                                            width = 3,
                                            
                                            div(
                                              class = "growth-filter-card",
                                              
                                              h3(
                                                icon("sliders", verify_fa = FALSE),
                                                " Analyze results"
                                              ),
                                              
                                              # Experimental project selector 삭제:
                                              # Site Search의 selected_ep_key()가 자동으로 해당 EP를 결정합니다.
                                              selectInput(
                                                "growth_metric",
                                                "Response metric",
                                                choices = metric_options,
                                                selected = "Mean_Height_m",
                                                width = "100%"
                                              ),
                                              
                                              selectizeInput(
                                                "growth_species_filter",
                                                "Species",
                                                choices = character(0),
                                                selected = character(0),
                                                multiple = TRUE,
                                                options = list(
                                                  plugins = list("remove_button"),
                                                  placeholder = "Select a site first"
                                                )
                                              ),
                                              
                                              selectizeInput(
                                                "growth_treatment_filter",
                                                "Treatment",
                                                choices = character(0),
                                                selected = character(0),
                                                multiple = TRUE,
                                                options = list(
                                                  plugins = list("remove_button"),
                                                  placeholder = "Select a site first"
                                                )
                                              ),
                                              
                                              radioButtons(
                                                "growth_x_axis",
                                                "X-axis",
                                                choices = c(
                                                  "Calendar year" = "Year",
                                                  "Measurement number" = "Measurement_Age"
                                                ),
                                                selected = "Year"
                                              ),
                                              
                                              actionButton(
                                                "growth_clear_filters",
                                                "Reset filters",
                                                icon = icon("rotate-left", verify_fa = FALSE),
                                                class = "growth-clear-button",
                                                width = "100%"
                                              ),
                                              
                                              tags$hr(),
                                              
                                              tags$p(
                                                class = "growth-note",
                                                icon("circle-info", verify_fa = FALSE),
                                                " Choose a site in Site Search, then open its details or Summary page. Hover over charts for exact values."
                                              )
                                            )
                                          ),
                                          
                                          column(
                                            width = 9,
                                            
                                            fluidRow(
                                              column(width = 4, uiOutput("growth_kpi_latest")),
                                              column(width = 4, uiOutput("growth_kpi_change")),
                                              column(width = 4, uiOutput("growth_kpi_samples"))
                                            ),
                                            
                                            # 두 차트를 한 줄에 나란히 배치
                                            fluidRow(
                                              column(
                                                width = 7,
                                                
                                                div(
                                                  class = "growth-card growth-trajectory-card",
                                                  
                                                  div(
                                                    class = "growth-card-header",
                                                    
                                                    div(
                                                      h2("Growth trajectory"),
                                                      p("Measurements over time, grouped by treatment.")
                                                    ),
                                                    
                                                    uiOutput("growth_status")
                                                  ),
                                                  
                                                  plotlyOutput("growth_trajectory_plot", height = "390px")
                                                )
                                              ),
                                              
                                              column(
                                                width = 5,
                                                
                                                div(
                                                  class = "growth-card growth-treatment-card",
                                                  
                                                  div(
                                                    class = "growth-card-header",
                                                    
                                                    div(
                                                      h2("Latest treatment comparison"),
                                                      p("Latest available result for each treatment.")
                                                    )
                                                  ),
                                                  
                                                  plotlyOutput("growth_treatment_plot", height = "390px")
                                                )
                                              )
                                            ),
                                            
                                            fluidRow(
                                              column(
                                                width = 12,
                                                
                                                div(
                                                  class = "growth-card growth-table-card",
                                                  
                                                  div(
                                                    class = "growth-card-header",
                                                    div(
                                                      h2("Measurement records"),
                                                      p("Source records for the selected site and active filters.")
                                                    )
                                                  ),
                                                  
                                                  DT::DTOutput("growth_table")
                                                )
                                              )
                                            )
                                          )
                                        )
                                      )
                                    )
                                    
                                  )
                                )
  ),
  footer_links
)
