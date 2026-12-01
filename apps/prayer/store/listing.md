# Vakit / Salah — mağaza metinleri

> Kategori: Yaşam Tarzı (iOS) / Yaşam Tarzı (Play). Yaş: 4+ / Herkes.
> Bağımsız bir uygulamadır: Diyanet İşleri Başkanlığı veya başka bir kurumla bağı yoktur. "Diyanet" yalnızca hesaplama yönteminin adıdır; metinlerde "resmî", "onaylı" denmez. Diyanet yöntemi resmî 2026 cetvelleriyle ±1 dakika test edildi (yüksek enlemde yaz aylarında imsak/yatsı tahminidir, uygulama bunu belirtir).
> Kur'an metni: Tanzil (CC BY 3.0, olduğu gibi), mealler: Elmalılı Hamdi Yazır, M. M. Pickthall, Kemenag RI. Şehirler: GeoNames (CC BY 4.0). Kaynaklar uygulamada "Kaynaklar ve lisanslar" ekranında.
> Ezan sesi yok (lisansı net, kaliteli bir kayıt bulunamadı): telefonun sesi, yumuşak çan (kendi sentezimiz) ya da sessiz. Metinlerde "ezan sesi" vaadi yok; "ezan vakti" anahtar kelime olarak kullanılır.
> Bildirimler: Android'de "Alarmlar ve hatırlatıcılar" izni (SCHEDULE_EXACT_ALARM, USE_EXACT_ALARM değil) istenir; verilmezse bildirim birkaç dakika gecikebilir. iPhone'da en fazla 60 bildirim planlanır, uygulama ara sıra açılmazsa ~1 hafta sonra durur (uygulama bunu söyler).
> Konum: yalnızca "Konumumu kullan"a basınca, bir kez ve yaklaşık (coarse); saklanmaz, gönderilmez. Gizlilik etiketi: konum toplanmaz (şehir cihazda kalır), analitik içeriksiz olay sayıları (şehir/konum asla).
> Namaz vakitleri, bildirimler ve Ramazan özellikleri ücretsizdir. Ödeme sistemi (RevenueCat) kurulana kadar uygulamada premium yok; metinlerde de premium/abonelik geçmez. Premium açılınca açıklamalara "PREMIUM: sınırsız favori ayet, günde 3 ayet, reklamsız" paragrafı ve abonelik cümlesi geri eklenir (git geçmişinde: bu satırdan önceki sürüm).
> Karakter sınırları (`python3` ile sayıldı): ad 30, alt başlık 30, kısa açıklama 80, anahtar kelimeler 100.

## Türkçe (tr-TR)

**Uygulama adı (30):** Vakit: Ezan Vakti ve Ayet
**Alt başlık – iOS (30):** Namaz vakitleri ve imsakiye
**Kısa açıklama – Play (80):** Namaz vakitleri, vakit bildirimi, imsakiye ve her gün bir ayet. Ramazan 2027 🌙
**Anahtar kelimeler – iOS (100):** namaz,vakitleri,imsakiye,iftar,sahur,ramazan,kıble,oruç,ezan,dua,kuran,hicri,cuma,teravih,kandil

**Açıklama:**
Vakit, namaz vakitlerini telefonunda hesaplar, vakit girince nazikçe haber verir ve her gün Kur'an'dan bir ayetle güne başlamanı sağlar. Ramazan'da iftar ve sahur geri sayımı, imsakiye ve günün ayeti hep elinin altında.

🕌 NAMAZ VAKİTLERİ
• İmsak, Güneş, Öğle, İkindi, Akşam, Yatsı — şimdiki vakit vurgulu
• Sonraki vakte saniye saniye geri sayım, günün saatine göre renk değiştiren gökyüzü
• Diyanet yöntemi resmî cetvellerle karşılaştırıldı (±1 dakika); Müslüman Dünya Birliği, Kemenag, Ümmü'l-Kurâ, ISNA dahil toplam 21 hesaplama yöntemi
• İkindi için asr-ı evvel / asr-ı sânî (Hanefî), yüksek enlem kuralı, her vakit için ±10 dakika ayar
• Aylık vakit cetveli; internetsiz çalışır

🔔 VAKİT BİLDİRİMLERİ
• Her vakit için aç/kapat ve istersen 5–45 dakika önce hatırlatma
• Örnek: "Öğle vakti — İstanbul 12:58"
• Telefonun sesi, yumuşak çan ya da sessiz

🌙 RAMAZAN
• İftara ve imsaka kalan süre ön planda, "Ramazan'ın 12. günü"
• Şehrine göre tam imsakiye: imsak ve iftar, Kadir Gecesi işaretli
• Sahur alarmı (imsaktan istediğin kadar önce) ve iftar bildirimi
• Her güne bir Ramazan ayeti, iftar duası; bayramda tebrik
• Ramazan 1448: 8 Şubat 2027 Pazartesi başlıyor, Ramazan Bayramı 9 Mart

📖 GÜNÜN AYETİ
• Rahmet, ümit, sabır, şükür, dua ve güzel ahlak üzerine 125 seçkin ayet
• Arapça (Tanzil, Osmanî hat) ve meal: Elmalılı Hamdi Yazır; İngilizce ve Endonezce meal de seçilebilir
• Sabah bildirimi, kaydet, kopyala, paylaş

🧭 CANLI KIBLE PUSULASI
• Telefonunu çevir; Kâbe işarete gelince hafifçe titrer, kıbleye döndüğünü bilirsin
• Manyetik sapma hesaba katılır; pusulası olmayan telefonda Kıble açısı ve Kâbe'ye mesafe

🏙️ İL, İLÇE VE ŞEHİRLER
• 81 il ve 973 ilçe: önce ilini, sonra ilçeni seç
• Yaklaşık 35.000 şehir ve ilçe internetsiz aranır ("kadikoy" yazınca Kadıköy bulunur)
• İstersen konumunla bir kez, yaklaşık olarak ilçeni bulur — hesap yok, konum takibi yok
• Başka şehirdeyken bile seçtiğin şehrin saatiyle gösterir

🌟 DİNİ GÜNLER VE CUMA
• Kandiller, Ramazan, bayramlar, Hicri yılbaşı ve Aşure: kaç gün kaldığını gör
• "Bu gece Berat Kandili": kandil akşamı ve bayram arifesinde nazik bir hatırlatma
• İstersen Cuma günleri öğleden önce "Hayırlı Cumalar" bildirimi

🔒 GİZLİLİK
• Hesap yok; ayarların ve favorilerin cihazında kalır, şifreli yedekle yeni telefona taşınır
• Şehrin ve konumun hiçbir analize gönderilmez

Namaz vakitleri, bildirimler ve Ramazan özellikleri her zaman ücretsiz.

Vakit bağımsız bir uygulamadır; Diyanet İşleri Başkanlığı veya başka bir kurumla bağlantısı yoktur. "Diyanet", uygulamadaki hesaplama yöntemlerinden birinin adıdır.

Koşullar: https://api.187-77-66-202.sslip.io/terms/prayer · Gizlilik: https://api.187-77-66-202.sslip.io/privacy/prayer

**Ekran görüntüsü başlıkları:**
1. Vakitler, saniyesi saniyesine 🕌
2. İftara ne kadar kaldı? 🌙
3. Ramazan imsakiyesi cebinde
4. Her gün Kur'an'dan bir ayet
5. Vakit girince nazikçe haber verir
6. Canlı Kıble pusulası 🧭
7. Kandiller ve bayramlar, hiçbirini kaçırma

---

## English (en-US)

**App name (30):** Salah: Prayer Times & Adhan
**Subtitle – iOS (30):** Ramadan, Qibla & daily verse
**Short description – Play (80):** Prayer times, adhan notifications, a daily Quran verse and Ramadan timetable 🌙
**Keywords – iOS (100):** muslim,namaz,athan,azan,iftar,suhoor,ramadan,qibla,quran,islam,mosque,dua,hijri,fajr,isha

**Description:**
Salah calculates prayer times on your phone, gently lets you know when each one begins and starts your day with a verse of the Quran. In Ramadan, the iftar and suhoor countdowns, the timetable and the day's verse are right where you need them.

🕌 PRAYER TIMES — Fajr, Sunrise, Dhuhr, Asr, Maghrib and Isha with the current one highlighted; a live countdown to the next prayer under a sky that follows the time of day; Muslim World League, ISNA, Umm al-Qura, Egyptian, Karachi, Moonsighting Committee, Diyanet, Kemenag, UOIF and more — 21 methods in all; standard or Hanafi Asr, a high-latitude rule and ±10-minute adjustments per prayer; a monthly timetable; works offline.
🔔 ADHAN NOTIFICATIONS — on or off per prayer, with an optional reminder 5–45 minutes before; e.g. "Dhuhr — London 12:09"; your phone's sound, a soft chime or silent.
🌙 RAMADAN — the iftar and suhoor countdown front and centre, "Day 12 of Ramadan"; the full timetable for your city with Laylat al-Qadr marked; a suhoor alarm and an iftar notification; a verse for every day of the month and the dua for breaking the fast; Ramadan 1448 begins on Monday, 8 February 2027.
📖 VERSE OF THE DAY — 125 hand-picked verses on mercy, hope, patience, gratitude, prayer and good character; the Arabic (Tanzil, Uthmani script) with the Pickthall translation, or Turkish or Indonesian; a morning notification, save, copy and share.
🧭 QIBLA & CITIES — a live Qibla compass: turn until the Kaaba reaches the marker and feel a gentle vibration when you face it (magnetic declination accounted for); the bearing and the distance to the Kaaba on phones without a compass; nearly 35,000 cities searchable offline, and all 81 provinces and 973 districts of Turkey to browse; use your location once, approximately — no account, no tracking; your chosen city's own clock even when you travel.

🌟 HOLY DAYS & FRIDAY — the holy nights, Ramadan, both Eids, the Islamic New Year and Ashura with a countdown; a gentle reminder on the evening of a holy night and the eve of an Eid; an optional Jumu'ah reminder before Dhuhr on Fridays.
🔒 PRIVATE — your settings and saved verses stay on your device; your city and location never go to analytics; move to a new phone with an encrypted backup code.

Prayer times, notifications and everything for Ramadan are free, always.

Salah is an independent app, not affiliated with the Turkish Presidency of Religious Affairs (Diyanet) or any other authority. "Diyanet" is the name of one of its calculation methods.

Terms: https://api.187-77-66-202.sslip.io/terms/prayer · Privacy: https://api.187-77-66-202.sslip.io/privacy/prayer

**Screenshot captions:**
1. Prayer times to the second 🕌
2. How long until iftar? 🌙
3. Your Ramadan timetable
4. A verse of the Quran every day
5. A gentle reminder at every prayer
6. A live Qibla compass 🧭
7. Holy nights and Eids, never missed

---

## Español (es-ES, es-MX)

**App name (30):** Oración: Horarios y Ramadán
**Subtitle – iOS (30):** Adhan, alquibla y aleya diaria
**Short description – Play (80):** Horarios de oración, avisos del adhan, una aleya diaria y horario de Ramadán 🌙
**Keywords – iOS (100):** musulmán,salat,azan,iftar,suhur,qibla,corán,islam,mezquita,dua,hégira,fajr,ayuno,rezar

**Descripción:**
Oración calcula los horarios de oración en tu teléfono, te avisa con suavidad cuando empieza cada uno y comienza tu día con una aleya del Corán. En Ramadán, la cuenta atrás para el iftar y el suhur, el calendario y la aleya del día están siempre a mano.

🕌 HORARIOS DE ORACIÓN — Fajr, amanecer, Dhuhr, Asr, Maghrib e Isha con la oración actual resaltada; cuenta atrás en directo hasta la siguiente bajo un cielo que sigue la hora del día; Liga Musulmana Mundial, ISNA, Umm al-Qura, Egipto, Karachi, Diyanet, Kemenag, UOIF y más — 21 métodos en total; Asr estándar o hanafí, regla para latitudes altas y ajuste de ±10 minutos por oración; calendario mensual; funciona sin conexión.
🔔 AVISOS DEL ADHAN — activa o desactiva cada oración, con un recordatorio opcional de 5 a 45 minutos antes; el sonido del teléfono, una campanilla suave o en silencio.
🌙 RAMADÁN — la cuenta atrás para el iftar y el suhur en primer plano, «Día 12 de Ramadán»; el calendario completo de tu ciudad con Laylat al-Qadr marcada; alarma de suhur y aviso de iftar; una aleya para cada día del mes y la dua para romper el ayuno.
📖 ALEYA DEL DÍA — 125 aleyas escogidas sobre misericordia, esperanza, paciencia, gratitud, oración y buen carácter; el árabe (Tanzil, escritura uthmani) con traducción al inglés, turco o indonesio; aviso por la mañana, guardar, copiar y compartir.
🧭 ALQUIBLA Y CIUDADES — una brújula de alquibla en vivo: gira hasta que la Kaaba llegue a la marca y notarás una vibración suave al quedar orientado (con la declinación magnética); la dirección y la distancia a la Kaaba en teléfonos sin brújula; casi 35.000 ciudades buscables sin conexión y las 81 provincias y 973 distritos de Turquía; tu ubicación una sola vez y de forma aproximada, sin cuenta y sin rastreo; la hora de la ciudad elegida incluso de viaje.

🌟 DÍAS SAGRADOS Y VIERNES — las noches sagradas, el Ramadán, los dos Eid, el Año Nuevo islámico y Ashura con cuenta atrás; un aviso suave la tarde de una noche sagrada y la víspera de un Eid; un recordatorio opcional del Yumu'a antes del Dhuhr los viernes.
🔒 PRIVACIDAD — tus ajustes y aleyas guardadas se quedan en tu dispositivo; tu ciudad y tu ubicación nunca van a las analíticas; pasa a un teléfono nuevo con una copia de seguridad cifrada.

Los horarios, los avisos y todo lo del Ramadán son gratis, siempre.

Salah es una app independiente, sin relación con la Presidencia de Asuntos Religiosos de Turquía (Diyanet) ni con otra autoridad. "Diyanet" es el nombre de uno de sus métodos de cálculo.

Condiciones: https://api.187-77-66-202.sslip.io/terms/prayer · Privacidad: https://api.187-77-66-202.sslip.io/privacy/prayer

**Screenshot captions:**
1. Horarios de oración al segundo 🕌
2. ¿Cuánto falta para el iftar? 🌙
3. Tu calendario de Ramadán
4. Cada día una aleya del Corán
5. Un aviso suave en cada oración
6. Brújula de alquibla en vivo 🧭
7. Noches sagradas y Eid, siempre a tiempo

---

## Português (pt-BR)

**App name (30):** Oração: Horários e Ramadã
**Subtitle – iOS (30):** Adhan, qibla, versículo do dia
**Short description – Play (80):** Horários de oração, avisos do adhan, versículo diário e calendário do Ramadã 🌙
**Keywords – iOS (100):** muçulmano,salat,azan,iftar,suhur,qibla,alcorão,islã,mesquita,dua,hégira,fajr,jejum,rezar

**Descrição:**
Oração calcula os horários de oração no seu celular, avisa com delicadeza quando cada um começa e abre o seu dia com um versículo do Alcorão. No Ramadã, a contagem regressiva para o iftar e o suhur, o calendário e o versículo do dia ficam sempre à mão.

🕌 HORÁRIOS DE ORAÇÃO — Fajr, nascer do sol, Dhuhr, Asr, Maghrib e Isha com a oração atual em destaque; contagem regressiva ao vivo até a próxima sob um céu que acompanha a hora do dia; Liga Mundial Muçulmana, ISNA, Umm al-Qura, Egito, Karachi, Diyanet, Kemenag, UOIF e mais — 21 métodos ao todo; Asr padrão ou hanafita, regra para altas latitudes e ajuste de ±10 minutos por oração; calendário mensal; funciona offline.
🔔 AVISOS DO ADHAN — ligue ou desligue cada oração, com um lembrete opcional de 5 a 45 minutos antes; o som do celular, um sino suave ou silencioso.
🌙 RAMADÃ — a contagem regressiva para o iftar e o suhur em primeiro plano, "12º dia do Ramadã"; o calendário completo da sua cidade com Laylat al-Qadr marcada; alarme de suhur e aviso de iftar; um versículo para cada dia do mês e a dua para quebrar o jejum.
📖 VERSÍCULO DO DIA — 125 versículos escolhidos sobre misericórdia, esperança, paciência, gratidão, oração e bom caráter; o árabe (Tanzil, escrita uthmani) com tradução em inglês, turco ou indonésio; aviso pela manhã, salvar, copiar e compartilhar.
🧭 QIBLA E CIDADES — uma bússola da qibla ao vivo: gire até a Caaba chegar à marca e sinta uma vibração suave quando estiver voltado para ela (com a declinação magnética); a direção e a distância até a Caaba em celulares sem bússola; quase 35 mil cidades pesquisáveis offline e as 81 províncias e 973 distritos da Turquia; use sua localização uma única vez e de forma aproximada, sem conta e sem rastreamento; o horário da cidade escolhida mesmo em viagem.

🌟 DIAS SAGRADOS E SEXTA — as noites sagradas, o Ramadã, os dois Eids, o Ano-Novo islâmico e Ashura com contagem regressiva; um lembrete suave na noite sagrada e na véspera de um Eid; um lembrete opcional do Jumu'ah antes do Dhuhr às sextas.
🔒 PRIVACIDADE — suas configurações e versículos salvos ficam no seu aparelho; sua cidade e localização nunca vão para as análises; leve tudo para um celular novo com um backup criptografado.

Horários, avisos e tudo do Ramadã são gratuitos, sempre.

Salah é um app independente, sem vínculo com a Presidência de Assuntos Religiosos da Turquia (Diyanet) ou outra autoridade. "Diyanet" é o nome de um dos seus métodos de cálculo.

Termos: https://api.187-77-66-202.sslip.io/terms/prayer · Privacidade: https://api.187-77-66-202.sslip.io/privacy/prayer

**Screenshot captions:**
1. Horários de oração ao segundo 🕌
2. Quanto falta para o iftar? 🌙
3. Seu calendário do Ramadã
4. Todo dia um versículo do Alcorão
5. Um lembrete suave a cada oração
6. Bússola da qibla ao vivo 🧭
7. Noites sagradas e Eids, sem esquecer

---

## Deutsch (de-DE)

**App name (30):** Gebetszeit: Ezan & Ramadan
**Subtitle – iOS (30):** Gebetszeiten, Qibla, Koranvers
**Short description – Play (80):** Gebetszeiten, Ezan-Erinnerungen, Ramadan-Imsakiye und täglich ein Koranvers 🌙
**Keywords – iOS (100):** namaz,vakti,imsakiye,iftar,sahur,adhan,moschee,islam,muslim,koran,dua,kibla,gebet,fasten

**Beschreibung:**
Gebetszeit berechnet die Gebetszeiten auf deinem Handy, erinnert dich sanft, wenn eine beginnt, und schenkt dir jeden Tag einen Vers aus dem Koran. Im Ramadan hast du den Countdown bis Iftar und Sahur, die Imsakiye und den Vers des Tages immer griffbereit.

🕌 GEBETSZEITEN — Fajr, Sonnenaufgang, Dhuhr, Asr, Maghrib und Ischa, das aktuelle Gebet hervorgehoben; Live-Countdown bis zum nächsten unter einem Himmel, der der Tageszeit folgt; die Diyanet-Methode wurde mit den offiziellen Tabellen verglichen, dazu Muslimische Weltliga, ISNA, Umm al-Qura, Kemenag, UOIF und mehr — 21 Methoden; Asr nach Standard oder hanafitisch, Regel für hohe Breiten und ±10 Minuten Anpassung je Gebet; Monatsübersicht; funktioniert offline.
🔔 EZAN-ERINNERUNGEN — für jedes Gebet ein- oder ausschaltbar, auf Wunsch 5 bis 45 Minuten vorher; Handy-Ton, sanfter Gong oder lautlos.
🌙 RAMADAN — der Countdown bis Iftar und Sahur im Mittelpunkt, „12. Tag des Ramadan“; die komplette Imsakiye für deine Stadt mit markierter Lailat al-Qadr; Sahur-Wecker und Iftar-Benachrichtigung; ein Vers für jeden Tag des Monats und das Bittgebet zum Fastenbrechen; Ramadan 1448 beginnt am Montag, 8. Februar 2027.
📖 VERS DES TAGES — 125 ausgewählte Verse über Barmherzigkeit, Hoffnung, Geduld, Dankbarkeit, Gebet und guten Charakter; Arabisch (Tanzil, uthmanische Schrift) mit türkischer, englischer oder indonesischer Übersetzung; Benachrichtigung am Morgen, speichern, kopieren, teilen.
🧭 QIBLA UND STÄDTE — ein Live-Qibla-Kompass: dreh dich, bis die Kaaba die Markierung erreicht, und spür eine sanfte Vibration, wenn du zur Qibla blickst (Missweisung berücksichtigt); Qibla-Richtung und Entfernung zur Kaaba auf Handys ohne Kompass; fast 35.000 Städte offline durchsuchbar („munchen“ findet München) und alle 81 Provinzen und 973 Bezirke der Türkei zum Auswählen; deinen Standort nur einmal und ungefähr nutzen, ohne Konto und ohne Tracking; die Uhrzeit deiner gewählten Stadt, auch auf Reisen.

🌟 HEILIGE TAGE UND FREITAG — die heiligen Nächte, der Ramadan, beide Feste, das islamische Neujahr und Aschura mit Countdown; eine sanfte Erinnerung am Abend einer heiligen Nacht und am Vorabend eines Festes; auf Wunsch eine Erinnerung an das Freitagsgebet vor Dhuhr.
🔒 PRIVATSPHÄRE — Einstellungen und gespeicherte Verse bleiben auf deinem Gerät; Stadt und Standort gehen nie in die Statistik; mit einem verschlüsselten Backup auf ein neues Handy umziehen.

Gebetszeiten, Benachrichtigungen und alles für den Ramadan sind immer kostenlos.

Salah ist eine unabhängige App ohne Verbindung zum türkischen Präsidium für Religionsangelegenheiten (Diyanet) oder einer anderen Behörde. „Diyanet“ ist der Name einer der Berechnungsmethoden.

Bedingungen: https://api.187-77-66-202.sslip.io/terms/prayer · Datenschutz: https://api.187-77-66-202.sslip.io/privacy/prayer

**Screenshot captions:**
1. Gebetszeiten auf die Sekunde 🕌
2. Wie lange noch bis Iftar? 🌙
3. Dein Ramadan-Kalender
4. Jeden Tag ein Vers aus dem Koran
5. Sanft erinnert zu jedem Gebet
6. Live-Qibla-Kompass 🧭
7. Heilige Nächte und Feste im Blick

---

## Français (fr-FR)

**App name (30):** Prière : Horaires & Ramadan
**Subtitle – iOS (30):** Adhan, qibla, verset du jour
**Short description – Play (80):** Horaires de prière, rappels de l'adhan, verset du jour et imsakiye du Ramadan 🌙
**Keywords – iOS (100):** salat,musulman,athan,iftar,suhour,qibla,coran,islam,mosquée,doua,hégire,fajr,imsakiye,jeûne

**Description :**
Prière calcule les horaires de prière sur ton téléphone, te prévient en douceur quand chacune commence et ouvre ta journée avec un verset du Coran. Pendant le Ramadan, le compte à rebours de l'iftar et du suhour, l'imsakiye et le verset du jour sont toujours à portée de main.

🕌 HORAIRES DE PRIÈRE — Fajr, lever du soleil, Dhuhr, Asr, Maghrib et Isha, la prière en cours mise en avant ; compte à rebours en direct jusqu'à la suivante sous un ciel qui suit l'heure de la journée ; UOIF (12°), Ligue islamique mondiale, ISNA, Umm al-Qura, Diyanet, Kemenag et d'autres — 21 méthodes en tout ; Asr standard ou hanafite, règle des hautes latitudes et ajustement de ±10 minutes par prière ; tableau mensuel ; fonctionne hors ligne.
🔔 RAPPELS DE L'ADHAN — chaque prière activable séparément, avec un rappel facultatif 5 à 45 minutes avant ; le son du téléphone, un carillon doux ou silencieux.
🌙 RAMADAN — le compte à rebours de l'iftar et du suhour au premier plan, « 12ᵉ jour du Ramadan » ; l'imsakiye complète de ta ville avec Laylat al-Qadr signalée ; alarme du suhour et notification de l'iftar ; un verset pour chaque jour du mois et l'invocation de la rupture du jeûne.
📖 VERSET DU JOUR — 125 versets choisis sur la miséricorde, l'espoir, la patience, la gratitude, la prière et le bon caractère ; l'arabe (Tanzil, écriture uthmanie) avec une traduction en anglais, turc ou indonésien ; notification le matin, enregistrer, copier, partager.
🧭 QIBLA ET VILLES — une boussole de qibla en direct : tourne jusqu'à ce que la Kaaba atteigne le repère et sens une douce vibration quand tu lui fais face (déclinaison magnétique prise en compte) ; la direction et la distance jusqu'à la Kaaba sur les téléphones sans boussole ; près de 35 000 villes consultables hors ligne, et les 81 provinces et 973 districts de Turquie ; ta position utilisée une seule fois, de façon approximative, sans compte ni suivi ; l'heure de la ville choisie, même en voyage.

🌟 JOURS SAINTS ET VENDREDI — les nuits saintes, le Ramadan, les deux Aïds, le Nouvel An de l'Hégire et Achoura avec un compte à rebours ; un doux rappel le soir d'une nuit sainte et la veille d'un Aïd ; un rappel facultatif de la prière du vendredi avant le Dhuhr.
🔒 CONFIDENTIALITÉ — tes réglages et versets enregistrés restent sur ton appareil ; ta ville et ta position ne partent jamais dans les statistiques ; passe à un nouveau téléphone avec une sauvegarde chiffrée.

Les horaires, les notifications et tout le Ramadan sont gratuits, pour toujours.

Salah est une app indépendante, sans lien avec la Présidence des affaires religieuses de Turquie (Diyanet) ni aucune autre autorité. « Diyanet » est le nom de l'une de ses méthodes de calcul.

Conditions : https://api.187-77-66-202.sslip.io/terms/prayer · Confidentialité : https://api.187-77-66-202.sslip.io/privacy/prayer

**Screenshot captions:**
1. Les horaires de prière à la seconde 🕌
2. Combien de temps avant l'iftar ? 🌙
3. Ton calendrier du Ramadan
4. Chaque jour un verset du Coran
5. Un doux rappel à chaque prière
6. Boussole de qibla en direct 🧭
7. Nuits saintes et Aïds, rien n'est oublié

---

## Bahasa Indonesia (id)

**App name (30):** Sholat: Jadwal & Adzan
**Subtitle – iOS (30):** Imsakiyah, kiblat, ayat harian
**Short description – Play (80):** Jadwal sholat, pengingat adzan, ayat Al-Qur'an harian, dan jadwal imsakiyah 🌙
**Keywords – iOS (100):** waktu,sholat,jadwal,imsakiyah,buka,puasa,sahur,ramadan,kiblat,quran,muslim,doa,hijriah,masjid

**Deskripsi:**
Sholat menghitung jadwal sholat langsung di ponselmu, mengingatkan dengan lembut saat waktunya tiba, dan membuka harimu dengan satu ayat Al-Qur'an. Saat Ramadan, hitung mundur berbuka dan imsak, jadwal imsakiyah, dan ayat hari ini selalu siap.

🕌 JADWAL SHOLAT — Subuh, Terbit, Dzuhur, Ashar, Maghrib, dan Isya dengan waktu sekarang disorot; hitung mundur ke waktu berikutnya di bawah langit yang mengikuti jam; Kemenag RI, Liga Muslim Dunia, ISNA, Ummul Qura, Singapura, Diyanet, dan lainnya — total 21 metode; Ashar standar atau Hanafi, aturan lintang tinggi, dan koreksi ±10 menit untuk tiap waktu; jadwal bulanan; bisa tanpa internet.
🔔 PENGINGAT ADZAN — atur tiap waktu sholat, dengan pengingat opsional 5–45 menit sebelumnya; suara ponsel, lonceng lembut, atau senyap.
🌙 RAMADAN — hitung mundur berbuka dan sahur di layar utama, "Hari ke-12 Ramadan"; jadwal imsakiyah lengkap untuk kotamu dengan Lailatul Qadar ditandai; alarm sahur dan notifikasi berbuka; satu ayat untuk setiap hari dan doa berbuka puasa.
📖 AYAT HARI INI — 125 ayat pilihan tentang rahmat, harapan, sabar, syukur, doa, dan akhlak mulia; teks Arab (Tanzil, rasm Utsmani) dengan terjemahan Kemenag RI, atau bahasa Inggris dan Turki; notifikasi pagi, simpan, salin, dan bagikan.
🧭 KIBLAT DAN KOTA — kompas kiblat langsung: berputarlah sampai Ka'bah mencapai penanda dan rasakan getaran lembut saat kamu menghadap kiblat (deklinasi magnetik diperhitungkan); arah dan jarak ke Ka'bah di ponsel tanpa kompas; hampir 35.000 kota bisa dicari tanpa internet; pakai lokasimu sekali saja dan secara perkiraan, tanpa akun dan tanpa pelacakan; jam kota pilihanmu, bahkan saat bepergian.

🌟 HARI BESAR DAN JUMAT — malam-malam mulia, Ramadan, Idulfitri dan Iduladha, Tahun Baru Islam, dan Asyura dengan hitungan mundur; pengingat lembut di malam mulia dan sehari sebelum hari raya; pengingat Jumat sebelum Dzuhur bila kamu mau.
🔒 PRIVASI — pengaturan dan ayat yang kamu simpan tetap di perangkatmu; kota dan lokasimu tidak pernah dikirim ke analitik; pindah ke ponsel baru dengan cadangan terenkripsi.

Jadwal sholat, notifikasi, dan semua fitur Ramadan selalu gratis.

Salah adalah aplikasi independen, tidak berafiliasi dengan Kepresidenan Urusan Agama Turki (Diyanet) atau otoritas lain. "Diyanet" adalah nama salah satu metode perhitungannya.

Ketentuan: https://api.187-77-66-202.sslip.io/terms/prayer · Privasi: https://api.187-77-66-202.sslip.io/privacy/prayer

**Screenshot captions:**
1. Jadwal sholat sampai ke detik 🕌
2. Berapa lama lagi berbuka? 🌙
3. Jadwal imsakiyah di genggaman
4. Setiap hari satu ayat Al-Qur'an
5. Pengingat lembut di setiap sholat
6. Kompas kiblat langsung 🧭
7. Malam mulia dan hari raya, selalu ingat
