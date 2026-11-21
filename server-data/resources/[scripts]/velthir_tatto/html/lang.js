/* Velthir Ink - UI language (NUI)
 * Source language is Turkish (tr) and the default: fixed texts in code and HTML are left unchanged.
 * Other languages use a source-text dictionary: LANG.<code> = { 'Turkish text': 'Translation' } and
 * LANG.<code>_patterns = [ [regex, 'template'] ] (for dynamic texts containing numbers / names).
 *
 * window.VT_applyLocale(locale)  - called with the cfg.locale sent by Lua (app.js applyTheme). 'tr' / unknown: leaves the page
 *                                  untouched (reverts if 'en' was applied before). undefined / null: does nothing.
 * window.VT_t(str)               - translates a single text into the current language (returns it unchanged if no entry).
 *
 * Template syntax (patterns): $1 = captured group, $t1 = captured group translated too, {1|one|many} = 'one' if group 1 is 1, otherwise 'many'.
 * Matching: exact match against the trimmed text node (leading / trailing whitespace is kept). Parts separated by " · "
 * are also translated one by one, so combined texts like "Sol Kol · %60 · 3 kat" need no separate entry.
 * Skipped: <script>, <style>, <textarea>, <noscript> content and user-typed input values.
 */
(function () {
  'use strict';

  var LANG = window.VT_LANG = window.VT_LANG || {};

  /* =====================================================================
   * ENGLISH: dictionary
   * ===================================================================== */
  LANG.en = {
    /* ---------- window / tabs ---------- */
    'Dövme kataloğu': 'Tattoo catalog',
    'Küçült': 'Minimize',
    'Küçült (ESC)': 'Minimize (ESC)',
    'Kapat': 'Close',
    'Kapat (ESC)': 'Close (ESC)',
    'Katalog': 'Catalog',
    'Özel tasarım': 'Custom design',
    'Add-on tasarımlarım': 'Add-on designs',
    'Mevcut dövmeler': 'Owned tattoos',
    'Seansı bitir': 'End session',
    'Yüz yüze seans': 'In-person session',
    'Müşteri': 'Customer',
    'Sanatçı': 'Artist',

    /* ---------- catalog ---------- */
    'Dövme ara': 'Search tattoos',
    'Desen ara': 'Search designs',
    'Saç / fade': 'Hair / fade',
    'Seçtiklerim': 'In cart',
    'Tüm koleksiyonlar': 'All collections',
    'Bu filtrede dövme yok.': 'No tattoos match this filter.',
    'üstünde': 'on you',
    'Seçimlerin:': 'Cart:',
    'Seçimlerin': 'Cart',
    'İndirim / zam': 'Discount / markup',
    'Toplam': 'Total',
    'Sipariş ver': 'Place order',
    'Teklif gönder': 'Send offer',
    'Teklifi yenile': 'Update offer',
    'Dövmeye başla': 'Start tattooing',
    'Henüz bir şey seçmedin. Soldan bölgeyi seç, katalogdan dövmeye dokun; üstünde canlı görünür.': 'You have not picked anything yet. Choose a zone on the left and tap a tattoo in the catalog; it shows live on you.',
    'Ödeme dövme tamamlanınca alınır.': 'Payment is taken when the tattoo is finished.',
    'Tasarım sunucuya yükleniyor…': 'Uploading the design to the server…',
    'Müşteri onayı bekleniyor.': 'Waiting for the customer to approve.',
    'Müşteri onayladı. Ödeme dövme tamamlanınca alınır.': 'The customer approved. Payment is taken when the tattoo is finished.',
    'Siparişin iletildi.': 'Your order was sent.',
    'Bekleyen siparişin var. Önce onu iptal et.': 'You have a pending order. Cancel it first.',
    'Kaldır': 'Remove',
    'Silinecek': 'To be removed',
    'Silme işaretli': 'Marked for removal',
    'Lazerle sil': 'Remove with laser',
    'Lazer silme için dövmeleri işaretle; seçimlerine eklenir.': 'Mark tattoos for laser removal; they are added to your cart.',
    'Silinecek dövmeleri işaretle. Seçimlere lazer silme olarak eklenir.': 'Mark the tattoos to remove. They are added to the cart as laser removal.',
    'Üzerinde kayıtlı dövme yok.': 'No tattoos on record.',
    'Bu bölge için hazırladığın bir tasarım var; tek tek silme için önce onu sepetten çıkar.': 'You have a design prepared for this zone; take it out of the cart before removing tattoos one by one.',

    /* ---------- zones (Lua config: zone names, direction buttons, ruler marks) ---------- */
    'Gövde': 'Torso',
    'Kafa / Boyun': 'Head / Neck',
    'Sol Kol': 'Left arm',
    'Sağ Kol': 'Right arm',
    'Sol Bacak': 'Left leg',
    'Sağ Bacak': 'Right leg',
    'Ön': 'Front',
    'Arka': 'Back',
    'Dış': 'Outer',
    'İç': 'Inner',
    'Yüz': 'Face',
    'Sol yan': 'Left side',
    'Sağ yan': 'Right side',
    'Tüm kol': 'Whole arm',
    'Tüm bacak': 'Whole leg',
    'Tüm çevre': 'All around',
    'Omuz': 'Shoulder',
    'Göğüs': 'Chest',
    'Göbek': 'Belly',
    'Bel': 'Waist',
    'Saç çizgisi': 'Hairline',
    'Göz': 'Eye',
    'Burun': 'Nose',
    'Ağız': 'Mouth',
    'Çene': 'Chin',
    'Dirsek': 'Elbow',
    'Bilek': 'Wrist',
    'Üst bacak': 'Upper leg',
    'Diz': 'Knee',
    'Ayak bileği': 'Ankle',

    /* ---------- grades (Lua config) ---------- */
    'Çırak': 'Apprentice',
    'Kıdemli Sanatçı': 'Senior Artist',
    'Stüdyo Sahibi': 'Studio Owner',

    /* ---------- collection names ---------- */
    'Klasik': 'Classic',
    'Plaj': 'Beach',
    'İş dünyası': 'Business',
    'Motorcu': 'Biker',
    'Hava yarışı': 'Air races',
    'Yılbaşı': 'Christmas',
    'Yılbaşı 2017': 'Christmas 2017',
    'Yılbaşı 2018': 'Christmas 2018',
    'Yılbaşı 3': 'Christmas 3',
    'Silah kaçakçılığı': 'Gunrunning',
    'İthalat / ihracat': 'Import / Export',
    'Lüks': 'Luxe',
    'Lüks 2': 'Luxe 2',
    'Kaçakçı': 'Smuggler',
    'Akrobasi': 'Stunt',
    'Yaz': 'Summer',
    'Yeni seri': 'New series',
    'Soygun': 'Heist',
    'Ada': 'Island',
    'Güvenlik': 'Security',

    /* ---------- custom design editor ---------- */
    'Taşı': 'Move',
    'Taşı (V)': 'Move (V)',
    'Fırça': 'Brush',
    'Fırça (B)': 'Brush (B)',
    'Silgi': 'Eraser',
    'Silgi (E)': 'Eraser (E)',
    'Metin ekle': 'Add text',
    'Şekil ekle': 'Add shape',
    'Görsel ekle': 'Add image',
    'Görsel içe aktar': 'Import image',
    'Mevcut olanı al': 'Load current',
    'Müşterinin mevcut dövmesini katman olarak yükle': "Load the customer's current tattoo as a layer",
    'Izgara': 'Grid',
    'Hizalama ızgarası': 'Alignment grid',
    'Geri al': 'Undo',
    'Geri al (Ctrl+Z)': 'Undo (Ctrl+Z)',
    'Yinele': 'Redo',
    'Yinele (Ctrl+Y)': 'Redo (Ctrl+Y)',
    'Ten zemin': 'Skin base',
    'Kılavuz': 'Guides',
    'Canlı önizleme': 'Live preview',
    'Katmanlar': 'Layers',
    'Yukarı': 'Up',
    'Yukarı al': 'Move up',
    'Aşağı': 'Down',
    'Aşağı al': 'Move down',
    'Kopyala': 'Duplicate',
    'Aynala': 'Flip',
    'Sil': 'Delete',
    'Portfolyo': 'Portfolio',
    'Tasarım adı': 'Design name',
    'Kaydet': 'Save',
    'Bu bölgeyi temizle': 'Clear this zone',
    'Bölgeyi temizle': 'Clear zone',
    'Bu bölgedeki tüm katmanlar silinsin mi?': 'Delete all layers in this zone?',
    'Temizle': 'Clear',
    'Kapalı': 'Disabled',
    'Kayıtlı tasarım yok.': 'No saved designs.',
    'Tasarımı sil': 'Delete design',
    'Portfolyodan silinsin mi?': 'Delete it from the portfolio?',
    'Tasarım açılamadı.': 'Could not open the design.',
    'Kaydedilecek katman yok.': 'There are no layers to save.',
    'Kaydedilemedi.': 'Could not save.',
    'Bu bölgede müşterinin özel dövmesi yok.': 'The customer has no custom tattoo in this zone.',
    'Mevcut dövme': 'Current tattoo',
    'Dosya çok büyük.': 'The file is too large.',
    'Görsel okunamadı.': 'Could not read the image.',
    'Görsel': 'Image',
    'Yapıştırılan': 'Pasted',
    'Metin': 'Text',
    'Şekil': 'Shape',
    'görsel': 'image',
    'metin': 'text',
    'şekil': 'shape',
    'çizim': 'drawing',
    'Katman yok': 'No layers',
    'Özellikler': 'Properties',
    'Bir katman seç ya da ekle. Tekerlek: boyut, Shift+tekerlek: döndür, oklar: kaydır.': 'Select or add a layer. Wheel: size, Shift+wheel: rotate, arrows: nudge.',
    'Ad': 'Name',
    'Boyut': 'Size',
    'Sertlik': 'Hardness',
    'Yoğunluk': 'Density',
    'Renk': 'Color',
    'Punto': 'Font size',
    'Aralık': 'Spacing',
    'Kavis': 'Curve',
    'Kontur': 'Outline',
    'Kontur rk.': 'Outline color',
    'Genişlik': 'Width',
    'Yükseklik': 'Height',
    'Çizgi': 'Line',
    'Çizgi rk.': 'Line color',
    'Dolgulu': 'Filled',
    'Dolgu rk.': 'Fill color',
    'Ölçek': 'Scale',
    'Açı': 'Angle',
    'Opaklık': 'Opacity',
    'Karışım': 'Blend',
    'Kenardan sar (yatay)': 'Wrap around the edge (horizontal)',
    'Çarp': 'Multiply',
    'Ekran': 'Screen',
    'Kaplama': 'Overlay',
    'Koyulaştır': 'Darken',
    'Açıklaştır': 'Lighten',
    'Yumuşak ışık': 'Soft light',
    'Halka': 'Ring',
    'Daire': 'Circle',
    'Yıldız': 'Star',
    'Kalp': 'Heart',
    'Elmas': 'Diamond',
    'Üçgen': 'Triangle',
    'Haç': 'Cross',
    'Hilal': 'Crescent',

    /* ---------- my add-on designs (artist) ---------- */
    'Resim bağlantısından kendi add-on dövme tasarımlarını hazırla. Kayıtlı tasarımı müşterinin bölgesine ayrı bir dövme olarak uygularsın; müşterinin mevcut dövmeleri silinmez.': "Build your own add-on tattoo designs from an image link. A saved design is applied to the customer's zone as a separate tattoo; the customer's existing tattoos are not removed.",
    'Yeni add-on tasarım · bölge seç': 'New add-on design · pick a zone',
    'Müşteriye uygula': 'Apply to customer',
    'Henüz kayıtlı add-on tasarımın yok. Yukarıdan bir bölge seçip resim bağlantısıyla tasarım hazırla.': 'You have no saved add-on designs yet. Pick a zone above and build a design from an image link.',
    'Add-on tasarımın silinsin mi?': 'Delete your add-on design?',
    'Özel görsel kapalı.': 'Custom images are disabled.',
    'Add-on tasarım kaydedildi.': 'Add-on design saved.',
    'Bu bölgedeki tüm özel dövmeler silinecek; önce silme seçimini kaldır.': 'All custom tattoos in this zone will be removed; clear the removal selection first.',
    'Bir bölgeye bir teklifte en fazla 3 add-on eklenir.': 'At most 3 add-ons can be added to one zone per offer.',
    'Bölgedeki dövmeler çok detaylı; bir tane daha eklenemiyor.': 'The tattoos in this zone are too detailed; another one cannot be added.',

    /* ---------- order status / items ---------- */
    'Onay bekleniyor': 'Awaiting approval',
    'Siparişin stüdyodaki sanatçılara iletildi. Sanatçı onaylayınca haber vereceğiz.': 'Your order was sent to the artists in the studio. We will let you know when an artist confirms.',
    'Onaylandı': 'Approved',
    'Dövme sürüyor': 'Tattoo in progress',
    'Koltuğa geçildi, iş devam ediyor.': 'You are in the chair; work is in progress.',
    'Siparişi iptal et': 'Cancel order',
    'Siparişin iptal edildi.': 'Your order was cancelled.',
    'özel tasarım': 'custom design',
    'özel dövme': 'custom tattoo',
    'özel': 'custom',
    'Özel dövme': 'Custom tattoo',
    'Özel görsel': 'Custom image',
    'Lazer silme: özel tasarım': 'Laser removal: custom design',
    'Lazer silme': 'Laser removal',

    /* ---------- tablet: session states ---------- */
    'Düzenleniyor': 'Editing',
    'Teklif bekliyor': 'Offer pending',
    'Koltuğa geçiliyor': 'Moving to the chair',
    'İşleniyor': 'In progress',
    'Bekliyor': 'Waiting',
    'Üstlenildi': 'Taken',
    'Boşta': 'Idle',
    'Sipariş aldı': 'Took an order',
    'Seansta': 'In session',
    'Dövme yapıyor': 'Tattooing',

    /* ---------- studio panel ---------- */
    'Stüdyo paneli': 'Studio panel',
    'Siparişler': 'Orders',
    'Ekip': 'Team',
    'Geçmiş': 'History',
    'Tasarımlarım': 'My designs',
    'İşletme': 'Business',
    'Yakındaki kişiyle yüz yüze seans: özel tasarım ve silme buradan yapılır': 'In-person session with someone nearby: custom designs and removal are done here',
    'Stüdyoda müşterinin yanında': 'In the studio, next to a customer, press',
    'ile de sipariş alıp başlatabilirsin.': 'to take and start orders too.',
    'Reddet': 'Decline',
    'Özel görsel içeriyor, rütben yetmiyor': 'Contains a custom image, your rank is too low',
    'Silme içeriyor, rütben yetmiyor': 'Contains removal, your rank is too low',
    'Siparişi al': 'Take order',
    'Bu stüdyoda değilsin': "You're not in this studio",
    'Bırak': 'Release',
    'İptal': 'Cancel',
    'Sırada': 'Queued',
    'İşlenecek bölgeler': 'Zones to be tattooed',
    'Görseli gör': 'View image',
    'Görsel açılamadı.': 'Could not open the image.',
    'stüdyo dışında': 'outside a studio',
    'Stüdyo dışında': 'Outside a studio',
    'Bugünkü işlerin': "Today's jobs",
    'Bugünkü ciron': "Today's revenue",
    'Kazancın (tahmini)': 'Your earnings (est.)',
    'Yeni siparişler': 'New orders',
    'Bekleyen sipariş yok. Müşteriler stüdyodaki katalogdan sipariş verir.': 'No pending orders. Customers order from the catalog in the studio.',
    'Üstlendiklerin': 'Your orders',
    'Üstlendiğin sipariş yok.': 'You have no accepted orders.',
    'Diğer sanatçılar': 'Other artists',
    'Çevrimiçi sanatçı yok.': 'No artists online.',
    'Çevrimiçi ekip': 'Team online',
    'Son işlerin': 'Recent jobs',
    'Henüz iş yok.': 'No jobs yet.',
    'İşletme ayarları için bir stüdyonun içinde olmalısın.': 'You must be inside a studio for the business settings.',
    'Bugün': 'Today',
    'Son 7 gün': 'Last 7 days',
    'Tüm stüdyolar bugün': 'All studios today',
    'Fiyat marjı': 'Price margin',
    'Katalog, özel tasarım ve silme fiyatlarına bu stüdyoda uygulanır. Kalan pay şirket kasasına, komisyon sanatçıya gider.': 'Applied to catalog, custom design and removal prices in this studio. The remainder goes to the company safe, the commission to the artist.',
    'Şirket kasası': 'Company safe',
    'Bakiye': 'Balance',
    'bilinmiyor': 'unknown',
    'Tutar': 'Amount',
    'Yatır': 'Deposit',
    'Çek': 'Withdraw',
    'Tutar gir.': 'Enter an amount.',
    'Kasadan çekildi.': 'Withdrawn from the safe.',
    'Kasaya yatırıldı.': 'Deposited into the safe.',
    'Resim bağlantısından bölgeye uyumlu bir dövme tasarımı hazırla. Kaydettiğin tasarımlar müşterilere kioskta': 'Build a zone-fitted tattoo design from an image link. Saved designs appear to customers at the kiosk as',
    'olarak görünür; müşteri seçer, sipariş verir, sen uygularsın.': '– customers pick one, order it, and you apply it.',
    'Yeni tasarım · bölge seç': 'New design · pick a zone',

    /* ---------- procedure panel (minigame) ---------- */
    'Müşteri koltuğa uzanınca iş başlayacak.': 'Work starts once the customer lies down in the chair.',
    'Dövme işleniyor': 'Tattoo in progress',
    'İşi bırak': 'Abandon job',
    'İşi bırak: ödeme alınmaz, sipariş sıraya döner': 'Abandon the job: no payment is taken, the order returns to the queue',
    'Basılı tut': 'Hold',
    'çizgiyi izle': 'follow the line',
    'Tık': 'Click',
    'iğne': 'needle',
    'Fare': 'Mouse',
    'sabit el': 'steady hand',
    'Sürükle': 'Drag',
    'kamera': 'camera',
    'Sipariş hazırlanıyor': 'Preparing the order',
    'Koltuktasın, ilk tur birazdan.': "You're in the chair; the first round starts shortly.",
    'Hazırlanıyor…': 'Preparing…',
    'Hazırlanıyor': 'Preparing',
    'Hazırlan…': 'Get ready…',
    'Tur tamamlandı': 'Round complete',
    'Elin titredi, tekrar dene': 'Your hand shook, try again',
    'Dövme işleniyor…': 'Tattooing…',
    'Basılı tutup işaretli noktadan başla, çizgiyi izle': 'Hold down, start at the marked point and follow the line',
    'İbre renkli yaydayken SPACE ya da tıkla': 'Press SPACE or click while the needle is over the colored arc',
    'İmleci halkanın içinde tut': 'Keep the cursor inside the ring',
    'Dövme tamamlandı': 'Tattoo complete',
    'tamam': 'done',
    'Önizleme sunucu tarafından reddedildi, tekrar dene.': 'The server rejected the preview, try again.',

    /* ---------- modals ---------- */
    'Bitir': 'End',
    'Vazgeç': 'Cancel',
    'Seans sonlandırılsın mı? Onaylanmamış değişiklikler kaybolur.': 'End the session? Unconfirmed changes will be lost.',
    'İş yarıda kalır, ödeme alınmaz ve sipariş sıraya döner. Emin misin?': 'The job is left unfinished, no payment is taken and the order returns to the queue. Are you sure?',
    'Dövme seansı': 'Tattoo session',
    'seninle yüz yüze bir dövme seansı başlatmak istiyor. Kabul edersen önizleme için soyunursun; ödeme ancak teklifi onaylayıp dövme bittiğinde alınır.': 'wants to start an in-person tattoo session with you. If you accept, you will undress for the preview; payment is only taken once you approve the offer and the tattoo is finished.',
    'Kabul et': 'Accept',
    'Teklif': 'Offer',
    'Önizleme şu an üzerinde. Onaylarsan sanatçı seni koltuğa alır; ödeme dövme tamamlanınca alınır.': 'The preview is on you now. If you approve, the artist seats you; payment is taken when the tattoo is finished.',
    'Sanatçı zammı': 'Artist markup',
    'Sanatçı indirimi': 'Artist discount',
    'Onayla': 'Approve',
    'Müşteri seç': 'Choose a customer',
    'Yakındaki kişilere yüz yüze seans isteği gönder. Özel tasarım ve silme bu yoldan yapılır.': 'Send an in-person session request to people nearby. Custom designs and removal are done this way.',

    /* ---------- customer HUD ---------- */
    'Dövme siparişin hazırlanıyor': 'Your tattoo order is being prepared',
    'Koltuktasın': "You're in the chair",
    'ayna': 'mirror',
    '×2 bitir': '×2 to end',
    '(açık)': '(on)',

    /* ---------- kiosk: map / list ---------- */
    'Nereye yaptıralım?': 'Where should it go?',
    'Bölgeler (←)': 'Zones (←)',
    'Vücut haritası': 'Body map',
    'Kendi görselim': 'My own image',
    'Resim bağlantısıyla özel dövme': 'Custom tattoo from an image link',
    'Dövmeci tasarımları': 'Artist designs',
    'Sanatçıların hazırladığı tasarımlar': 'Designs made by the artists',
    'Dövme yaptırmak istediğin bölgeye dokun.': 'Tap the zone where you want a tattoo.',
    'Sağ / sol': 'Right / left',
    ', karakterinin kendi tarafıdır.': ", as seen from your character's own side.",
    'Üstümdekiler': 'My tattoos',
    'görsel için seç': 'pick for image',
    'seçildi': 'selected',
    'Sepetten çıkar': 'Remove from cart',
    'Yeniden yaptır': 'Get it again',
    'Sepete ekle': 'Add to cart',
    'Mürekkep': 'Ink',
    'Düzenle': 'Edit',
    'Güncelle': 'Update',

    /* ---------- kiosk: artist designs ---------- */
    'Dövmecilerin hazırladığı tasarımlar. Birini seç, fişe eklenir; siparişi alan sanatçı uygular.': 'Designs made by the tattoo artists. Pick one to add it to your slip; the artist who takes the order applies it.',
    'Hepsi': 'All',
    'Yükleniyor…': 'Loading…',
    'fişte': 'on slip',
    'Fişte': 'On slip',
    'Fişe ekle': 'Add to slip',
    'Bu bölgede henüz dövmeci tasarımı yok.': 'No artist designs for this zone yet.',
    'Dövmeci tasarımı': 'Artist design',
    'Dövmeci tasarımı için stüdyoda sanatçı olmalı.': 'An artist must be in the studio for an artist design.',
    'Bir bölgeye bir siparişte en fazla 3 görsel eklenir.': 'At most 3 images can be added to one zone per order.',
    'Tasarım eklenemedi.': 'Could not add the design.',
    'Tasarım yüklenemedi.': 'Could not upload the design.',
    'Görsel yüklenemedi.': 'Could not upload the image.',

    /* ---------- kiosk: custom image ---------- */
    'Dövme adı': 'Tattoo name',
    'Örn. Kartal (zorunlu)': 'e.g. Eagle (required)',
    'Resim bağlantısı (https://...)': 'Image link (https://...)',
    'Yükle': 'Load',
    "Resmin bağlantısını yapıştırıp Yükle'ye bas. Beyaz zeminli logo ve çizimler en iyi sonucu verir.": 'Paste the image link and press Load. Logos and drawings on a white background work best.',
    'Köşe: orantılı boyut (Shift: serbest) · kenar: tek yönde uzat · yuvarlak: döndür · içeriden sürükle: taşı. Tüm kol / bacak / çevre seçilince görsel çevrenin tamamına (iç kısım dahil) yayılır.': 'Corner: proportional size (Shift: free) · edge: stretch one way · round handle: rotate · drag inside: move. With Whole arm / leg / All around selected, the image spreads over the whole circumference (inner side included).',
    'Döndür': 'Rotate',
    'Yatay': 'Horizontal',
    'Dikey': 'Vertical',
    'Koyuluk': 'Darkness',
    'Biçim': 'Mode',
    'Renkli': 'Color',
    'Siyah eşiği': 'Black threshold',
    'Beyaz silme': 'White removal',
    'Beyaz zemini sil': 'Remove white background',
    'Izgara (karakterde)': 'Grid (on character)',
    'Sığdır': 'Fit',
    'Orantılı sığdır, genişlik / yükseklik sıfırlanır': 'Fit proportionally; width / height are reset',
    'Kapla': 'Cover',
    'Görseli seçili yönün tamamına yay (kol / bacak için Tüm çevre ile tam kaplama)': 'Spread the image over the whole selected side (for full arm / leg coverage use All around)',
    'Bu görseli ekle ve aynı bölgeye bir tane daha ekle': 'Add this image and add another one to the same zone',
    'Bir tane daha': 'Add another',
    'Kendi görselin': 'Your own image',
    'Kendi görselin için bölge seç': 'Pick a zone for your own image',
    'Şimdi bölgeyi seç': 'Now pick a zone',
    'Vazgeçmek için ESC': 'ESC to cancel',
    'Kendi görselin için stüdyoda sanatçı olmalı.': 'An artist must be in the studio for your own image.',
    'Görselin fişe eklendi.': 'Your image was added to the slip.',
    'Bu bölge için fişte bir görsel var; silmeden önce onu fişten çıkar.': 'There is an image on your slip for this zone; take it off the slip before removing.',
    'Bu bölgedeki mevcut dövmelerin silinmez; yeni görsel ayrı bir dövme olarak üstüne eklenir.': 'Your existing tattoos in this zone are not removed; the new image is added on top as a separate tattoo.',
    'Bir resim bağlantısı yapıştır.': 'Paste an image link.',
    'İndiriliyor': 'Downloading',
    'Zaman aşımı.': 'Timed out.',
    'Yükleme zaman aşımına uğradı.': 'The upload timed out.',
    'İndirilemedi.': 'Could not download.',
    'Görsel sunucuda kabul edilmedi.': 'The server did not accept the image.',
    'Dövmeye bir ad ver; sonradan tek tek silebilmen için gerekli.': 'Give the tattoo a name; it is needed so you can remove it individually later.',
    'Görsel çok detaylı; boyutu küçültüp tekrar dene.': 'The image is too detailed; reduce its size and try again.',
    'Gönderiliyor': 'Sending',
    'Yüklenemedi.': 'Could not upload.',

    /* ---------- kiosk: worn items / cart / receipt ---------- */
    'Silmek istediğini işaretle; lazer silme olarak sepete eklenir.': 'Mark what you want removed; it is added to the cart as laser removal.',
    'Lazer silme sanatçı ile yapılır. Stüdyoda sanatçı olduğunda sipariş verebilirsin.': 'Laser removal is done by an artist. You can place an order when an artist is in the studio.',
    'Özel tasarımlar (hepsi)': 'Custom designs (all)',
    'Sipariş fişi': 'Order slip',
    'Sepeti kapat': 'Close cart',
    'Sepet boş': 'Slip is empty',
    'Fiş boş': 'Slip is empty',
    'Fiş boş. Listeden bir dövmeye': 'Slip is empty. Press',
    'ya da çift tıkla.': 'or double-click a tattoo in the list.',
    'gönderildi': 'sent',
    'Siparişi güncelle': 'Update order',
    'Hemen satın al': 'Buy now',
    'Sanatçı çağır': 'Call an artist',
    'Açık': 'Open',
    'Lazerle silindi': 'Laser removed',
    'Silinmiş': 'Deleted',
    'Benim işlerim': 'My jobs',
    'Stüdyonun işleri': 'Studio jobs',
    'Stüdyonun son işleri': 'Recent studio jobs',
    'Self servis': 'Self-service',
    'Stüdyo': 'Studio',
    'Komisyon': 'Commission',
    'Henna': 'Henna',
    'Bu stüdyoyu satın al': 'Buy this studio',
    'Onaylamak için tekrar bas': 'Press again to confirm',
    'Katalog, özel tasarım ve silme fiyatlarına bu stüdyoda uygulanır. Kalan pay stüdyo kasasına, komisyon sanatçıya gider.': 'Applied to catalog, custom design and removal prices in this studio. The remainder goes to the studio safe, the commission to the artist.',
    'Stüdyo kasası': 'Studio safe',
    'Ekip yönetimi': 'Staff',
    'Çevrimiçi': 'Online',
    'Çevrimdışı': 'Offline',
    'Kov': 'Fire',
    'Henüz çalışan yok.': 'No employees yet.',
    'Oyuncu ID': 'Player ID',
    'İşe al': 'Hire',
    'İşe alacağın oyuncu yanında durmalı.': 'The player you hire must stand next to you.',
    'Stüdyoyu sat': 'Sell studio',
    'Geri ödeme': 'Pay back',
    'Satınca stüdyo boşa çıkar, ekip dağılır. Kasadaki para da bankana yatar.': 'Selling frees the studio and dismisses the staff. The money in the safe goes to your bank too.',
    'Oyuncu ID gir.': 'Enter a player ID.',
    'Komisyon kaydedildi.': 'Commission saved.',
    'Sanatçı müsait': 'Artist available',
    'Sanatçı yok · kendin uygula': 'No artist · apply it yourself',
    'Bölgeye dokun': 'Tap a zone',
    'şablon': 'stencil',
    'Sanatçı yok': 'No artist',
    'Ödeme dövme bitince alınır.': 'Payment is taken when the tattoo is finished.',
    'Sanatçı siparişini aldı, artık değiştirilemez.': 'The artist took your order; it can no longer be changed.',
    'Silme için görsel hazırlanamadı.': 'Could not prepare the image for removal.',
    'Siparişin stüdyodaki sanatçılara iletildi.': 'Your order was sent to the artists in the studio.',
    'Siparişin güncellendi.': 'Your order was updated.',
    'Sanatçı bekleniyor': 'Waiting for an artist',
    'Sıradaki sensin. Beklerken siparişini değiştirebilirsin.': "You're next. You can edit your order while you wait.",
    'Stüdyodan ayrılma; sanatçı yanına gelip seni koltuğa alacak.': "Don't leave the studio; the artist will come to you and seat you.",
    'sıra': 'queue',
    'fiş': 'slip',
    'Stüdyoda sanatçı kalmadı; kendi görselin sanatçı olmadan kullanılamaz, fişten çıkarıldı.': 'No artist is left in the studio; your own image cannot be used without an artist and was taken off the slip.',
    'Lazer silme sanatçıyla yapılır; silme seçimlerin sepetten çıkarıldı.': 'Laser removal is done by an artist; your removal selections were taken out of the cart.',
    'Stüdyoda sanatçı kalmadı: kendin satın alabilirsin.': 'No artist is left in the studio: you can buy it yourself.',
    'Stüdyoya bir sanatçı geldi: siparişini ona iletebilirsin.': 'An artist has arrived in the studio: you can send your order to them.',

    /* ---------- kiosk: key hints / camera ---------- */
    'gez': 'browse',
    'ekle / çıkar': 'add / remove',
    'bölgeler': 'zones',
    'bölge': 'zone',
    'sepet': 'cart',
    'döndür': 'rotate',
    'Tekerlek': 'Wheel',
    'yakınlaş': 'zoom',
    'kapat': 'close',
    'Sola döndür': 'Rotate left',
    'Sağa döndür': 'Rotate right',
    'Uzaklaş': 'Zoom out',
    'Yakınlaştır': 'Zoom',
    'Yaklaş': 'Zoom in',
    'Üstümü çıkar': 'Take off top'
  };

  /* =====================================================================
   * ENGLISH: patterns (dynamic texts)
   * ===================================================================== */
  LANG.en_patterns = [
    /* percent: "%60" -> "60%" (per part, also in " · " separated texts) */
    [/^%(-?\d+(?:[.,]\d+)?)$/, '$1%'],

    /* app.js: title / catalog */
    [/^Müşteri: (.*) \[(.*)\]$/, 'Customer: $1 [$2]'],
    [/^(\d+) dövme$/, '$1 {1|tattoo|tattoos}'],
    [/^Daha fazla göster \((\d+)\)$/, 'Show more ($1)'],
    [/^Tasarım çok büyük \((\d+) KB\)\. Görselleri küçült veya sadeleştir\.$/, 'The design is too large ($1 KB). Shrink or simplify the images.'],
    [/^"(.*)" müşterinin üstüne eklendi\.$/, '"$1" was added on top of the customer.'],
    [/^Silme (\$[\d.,]+)$/, 'Removal $1'],
    [/^üstünde %(\d+)$/, 'on you $1%'],

    /* item names */
    [/^Özel tasarım: (.*)$/, 'Custom design: $t1'],
    [/^Özel görsel: (.*)$/, 'Custom image: $t1'],
    [/^Lazer silme: (.*)$/, 'Laser removal: $t1'],
    [/^(Dövmeci tasarımı|Kendi görselin): (.*)$/, '$t1: $2'],
    [/^(Dövmeci tasarımı|Kendi görselin) ×(\d+)$/, '$t1 ×$2'],
    [/^Kendi görselin · (.*)$/, 'Your own image · $t1'],
    [/^Kendi görselim \((\d+)\)$/, 'My own image ($1)'],
    [/^Üstümdekiler \((\d+)\)$/, 'My tattoos ($1)'],

    /* numbers */
    [/^(\d+) kalem$/, '$1 {1|item|items}'],
    [/^(\d+) kat$/, '$1 {1|layer|layers}'],
    [/^(\d+) desen$/, '$1 {1|design|designs}'],
    [/^(\d+) üstünde$/, '$1 on you'],
    [/^(\d+) iş$/, '$1 {1|job|jobs}'],
    [/^(\d+) dk$/, '$1 min'],
    [/^(\d+) sa$/, '$1 h'],
    [/^(\d+) \/ (\d+) tur$/, '$1 / $2 {2|round|rounds}'],
    [/^tur (\d+)\/(\d+)$/, 'round $1/$2'],
    [/^(\d+) bölge kaldı$/, '$1 {1|zone|zones} left'],
    [/^(.*) bölgesi$/, '$t1 zone'],

    /* henna */
    [/^Henna \((\d+) gün sonra silinir\)$/, 'Henna (removed after $1 {1|day|days})'],
    [/^Henna \((\d+) gün\)$/, 'Henna ($1 {1|day|days})'],
    [/^Henna — (\d+) gün sonra kendiliğinden silinir$/, 'Henna — fades on its own after $1 {1|day|days}'],

    /* order status */
    [/^(.+) siparişini aldı\. Stüdyoda kal; hazır olunca seni koltuğa alacak\.$/, '$t1 took your order. Stay in the studio; they will seat you when ready.'],
    [/^(.+) siparişini aldı$/, '$t1 took your order'],
    [/^Sırada (\d+)\. Beklerken katalogda gezinmeye devam edebilirsin\.$/, 'You are #$1 in the queue. You can keep browsing the catalog while you wait.'],
    [/^Sırada (\d+)$/, 'Queue $1'],
    [/^Bir siparişe en fazla (\d+) kalem eklenebilir\.$/, 'An order can have at most $1 items.'],
    [/^Sipariş fişi \((\d+) kalem\)$/, 'Order slip ($1 {1|item|items})'],
    [/^"(.*)" fişe eklendi\.$/, '"$1" was added to the slip.'],
    [/^Stüdyoda sanatçı yok: kendin uygularsın \(fiyat ×(.+)\)\.$/, 'No artist in the studio: you apply it yourself (price ×$1).'],
    [/^Bu siparişte (\d+) görsel hazır; yenisi üstüne eklenir\.$/, 'This order already has $1 {1|image|images}; the new one is added on top.'],

    /* studio panel */
    [/^komisyon %(.+)$/, 'commission $1%'],
    [/^(.*?) \+(\d+) kalem$/, '$1 +$2 more {2|item|items}'],
    [/^Sipariş #(\d+) · (.*)\. Uygun değilse siparişi reddedebilirsin\.$/, 'Order #$1 · $t2. You can decline the order if it is not suitable.'],
    [/^Kişi #(\d+)$/, 'Person #$1'],
    [/^Örnek: (.*)$/, 'Example: $1'],
    [/^Fark: (.*)$/, 'Difference: $1'],
    [/^İndirim: (.*)$/, 'Discount: $1'],

    /* editor layer names */
    [/^Çizim (\d+)$/, 'Drawing $1'],
    [/^(.+) kopya$/, '$t1 copy'],

    /* procedure panel / HUD */
    [/^Çizgi %(\d+)$/, 'Line $1%'],
    [/^Hata (\d+)\/(\d+)$/, 'Misses $1/$2'],
    [/^İsabet (\d+)\/(\d+)$/, 'Hits $1/$2'],
    [/^Sanatçı: (.*)$/, 'Artist: $t1'],
    [/^(.*) için koltuk hazırlanıyor\.$/, 'Preparing the chair for $t1.'],
    [/^Rütbe (\d+)$/, 'Grade $1']
  ];

  LANG.en['yüz üstü'] = 'face down';

  /* =====================================================================
   * TURKISH: the UI source text is Turkish; only the English labels that come from
   * shared/config.lua (grades, editor directions, guide marks) need translating.
   * Other languages must list these English keys too (see html/locales/*.js).
   * ===================================================================== */
  LANG.tr = {
    'Apprentice': 'Çırak', 'Artist': 'Sanatçı', 'Senior Artist': 'Kıdemli Sanatçı', 'Studio Owner': 'Stüdyo Sahibi',
    'Front': 'Ön', 'Back': 'Arka', 'Outer': 'Dış', 'Inner': 'İç', 'Face': 'Yüz', 'Left side': 'Sol yan', 'Right side': 'Sağ yan',
    'All around': 'Tüm çevre', 'Whole arm': 'Tüm kol', 'Whole leg': 'Tüm bacak',
    'Shoulder': 'Omuz', 'Chest': 'Göğüs', 'Belly': 'Göbek', 'Waist': 'Bel', 'Hairline': 'Saç çizgisi', 'Eye': 'Göz',
    'Nose': 'Burun', 'Mouth': 'Ağız', 'Chin': 'Çene', 'Elbow': 'Dirsek', 'Wrist': 'Bilek', 'Upper leg': 'Üst bacak',
    'Knee': 'Diz', 'Ankle': 'Ayak bileği'
  };

  /* Applied to every text after translation (even without a dictionary entry): "$1.234" (tr-TR) -> "$1,234" */
  LANG.en_post = [
    [/\$(\d{1,3}(?:\.\d{3})+)(?!\d)/g, function (all, n) { return '$' + n.replace(/\./g, ','); }]
  ];

  /* =====================================================================
   * Engine
   * ===================================================================== */
  var SKIP = { SCRIPT: 1, STYLE: 1, TEXTAREA: 1, NOSCRIPT: 1 };
  var ATTRS = ['placeholder', 'title', 'aria-label', 'alt', 'data-tip', 'data-label', 'data-stamp'];   // data-tip: ui.js moves 'title' here (tooltip bubble)
  var SEP = /(\s*·\s*)/;

  var current = 'tr';       // applied language
  var dict = null;          // active dictionary
  var pats = null;          // active patterns
  var post = null;          // active post-processing rules
  var cache = new Map();    // trimmed text -> translation | false
  var textRec = new WeakMap();   // node -> { tr, en } (for undo + avoiding re-translating English)
  var attrRec = new WeakMap();   // element -> { name: { tr, en } }
  var observer = null;
  var origLang = null;

  var has = Object.prototype.hasOwnProperty;

  function expand(rep, m, depth) {
    return rep
      // {n|one|many}, or {n|one|few|many} (Polish-style: 2-4 / 22-24 ... = few, otherwise many)
      .replace(/\{(\d)\|([^|}]*)\|([^|}]*)(?:\|([^}]*))?\}/g, function (all, n, one, few, many) {
        var v = parseInt(m[n], 10);
        if (v === 1) return one;
        if (many === undefined) return few;
        var d = v % 10, h = v % 100;
        return (d >= 2 && d <= 4 && (h < 12 || h > 14)) ? few : many;
      })
      .replace(/\$(t?)(\d)/g, function (all, t, n) {
        var g = m[n] == null ? '' : m[n];
        if (!t) return g;
        var r = tr(g, depth + 1);
        return r == null ? g : r;
      });
  }

  // trimmed, whitespace-collapsed text -> translation or null
  function tr(core, depth) {
    if (!core || depth > 4) return null;
    if (has.call(dict, core)) return dict[core];
    var i, m;
    for (i = 0; i < pats.length; i++) {
      m = pats[i][0].exec(core);
      if (m) return expand(pats[i][1], m, depth);
    }
    if (core.indexOf('·') !== -1) {
      var parts = core.split(SEP);
      var changed = false;
      for (i = 0; i < parts.length; i += 2) {
        var seg = parts[i];
        if (!seg) continue;
        var r = tr(seg, depth + 1);
        if (r != null && r !== seg) { parts[i] = r; changed = true; }
      }
      if (changed) return parts.join('');
    }
    return null;
  }

  function translateString(s) {
    if (!dict || typeof s !== 'string' || !s) return null;
    var m = /^(\s*)([\s\S]*?)(\s*)$/.exec(s);
    var core = m[2];
    if (!core) return null;
    var key = core.replace(/\s+/g, ' ');
    var r = cache.get(key);
    if (r === undefined) {
      r = tr(key, 0);
      if (r == null) r = key;
      if (post.length && r.indexOf('$') !== -1) {
        for (var i = 0; i < post.length; i++) r = r.replace(post[i][0], post[i][1]);
      }
      if (r === key) r = false;
      if (cache.size > 4000) cache.clear();
      cache.set(key, r);
    }
    return r === false ? null : m[1] + r + m[3];
  }

  function doText(node) {
    var p = node.parentNode;
    if (p && SKIP[p.nodeName]) return;
    var v = node.nodeValue;
    var rec = textRec.get(node);
    if (rec && rec.en === v) return;          // already translated, skip
    var out = translateString(v);
    if (out == null || out === v) return;
    textRec.set(node, { tr: v, en: out });
    node.nodeValue = out;
  }

  function doAttr(el, name) {
    var v = el.getAttribute(name);
    if (!v) return;
    var recs = attrRec.get(el);
    if (recs && recs[name] && recs[name].en === v) return;
    var out = translateString(v);
    if (out == null || out === v) return;
    if (!recs) { recs = {}; attrRec.set(el, recs); }
    recs[name] = { tr: v, en: out };
    el.setAttribute(name, out);
  }

  function walk(node) {
    var t = node.nodeType;
    if (t === 3) { doText(node); return; }
    if (t !== 1 || SKIP[node.nodeName]) return;
    for (var i = 0; i < ATTRS.length; i++) if (node.hasAttribute(ATTRS[i])) doAttr(node, ATTRS[i]);
    for (var c = node.firstChild; c; c = c.nextSibling) walk(c);
  }

  function onMutations(list) {
    for (var i = 0; i < list.length; i++) {
      var r = list[i];
      if (r.type === 'characterData') {
        if (r.target.nodeType === 3) doText(r.target);
      } else if (r.type === 'attributes') {
        if (r.target.nodeType === 1 && !SKIP[r.target.nodeName]) doAttr(r.target, r.attributeName);
      } else {
        for (var j = 0; j < r.addedNodes.length; j++) walk(r.addedNodes[j]);
      }
    }
    observer.takeRecords();   // drop records of our own writes: no loop
  }

  function restore(node) {
    var t = node.nodeType;
    if (t === 3) {
      var rec = textRec.get(node);
      if (rec && rec.en === node.nodeValue) node.nodeValue = rec.tr;
      textRec.delete(node);
      return;
    }
    if (t !== 1) return;
    var recs = attrRec.get(node);
    if (recs) {
      for (var name in recs) if (node.getAttribute(name) === recs[name].en) node.setAttribute(name, recs[name].tr);
      attrRec.delete(node);
    }
    for (var c = node.firstChild; c; c = c.nextSibling) restore(c);
  }

  function start(locale) {
    current = locale;
    dict = LANG[locale];
    pats = LANG[locale + '_patterns'] || [];
    post = LANG[locale + '_post'] || [];
    cache.clear();
    if (origLang === null) origLang = document.documentElement.getAttribute('lang') || '';
    document.documentElement.setAttribute('lang', locale);
    if (!observer) {
      observer = new MutationObserver(onMutations);
    } else {
      observer.disconnect();
    }
    walk(document.documentElement);
    observer.takeRecords();
    observer.observe(document.documentElement, {
      childList: true, characterData: true, subtree: true,
      attributes: true, attributeFilter: ATTRS
    });
  }

  function stop() {
    if (observer) { observer.disconnect(); observer.takeRecords(); }
    restore(document.documentElement);
    if (origLang !== null) {
      if (origLang) document.documentElement.setAttribute('lang', origLang); else document.documentElement.removeAttribute('lang');
    }
    origLang = null;
    current = 'tr';
    dict = null;
    pats = null;
    post = null;
    cache.clear();
  }

  window.VT_applyLocale = function (locale) {
    if (locale == null || locale === '') return;          // no language in cfg: keep current state
    var l = String(locale).toLowerCase().split(/[-_]/)[0];
    if (!has.call(LANG, l)) l = 'en';                     // unknown language: English
    stop();
    start(l);
  };

  window.VT_t = function (s) {
    var out = translateString(s);
    return out == null ? s : out;
  };
})();
