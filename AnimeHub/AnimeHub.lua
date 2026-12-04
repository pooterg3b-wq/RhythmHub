-- AnimeHub V16.1 EXPERIMENTAL | local post-question learning for authorized solo practice.
-- Public title catalog and permission-checked reference-image matching; no answer automation.
local Http=game:GetService("HttpService")
local UIS=game:GetService("UserInputService")
local Players=game:GetService("Players")
local parent=Players.LocalPlayer:WaitForChild("PlayerGui")
local db=Http:JSONDecode([==[[{"title":"Naruto","aliases":[],"characters":["Naruto Uzumaki","Sasuke Uchiha","Sakura Haruno","Kakashi Hatake","Gaara","Rock Lee","Neji Hyuga","Hinata Hyuga","Shikamaru Nara","Orochimaru"],"evidence":"Candidate only"},{"title":"Naruto Shippuden","aliases":["Naruto: Shippuden","Naruto Shippuuden"],"characters":["Naruto Uzumaki","Hashirama Senju","Madara Uchiha","Itachi Uchiha","Obito Uchiha","Minato Namikaze","Pain","Nagato","Konan","Killer Bee","Sasuke Uchiha","Kakashi Hatake"],"evidence":"Screenshot inference; exact accepted answer unverified"},{"title":"Boruto: Naruto Next Generations","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Dragon Ball","aliases":[],"characters":["Goku","Bulma","Krillin","Master Roshi","Yamcha","Tien Shinhan","Piccolo"],"evidence":"Candidate only"},{"title":"Dragon Ball Z","aliases":[],"characters":["Goku","Vegeta","Gohan","Piccolo","Trunks","Frieza","Cell","Majin Buu","Krillin"],"evidence":"Candidate only"},{"title":"Dragon Ball Super","aliases":[],"characters":["Goku","Vegeta","Beerus","Whis","Jiren","Goku Black","Zamasu","Hit","Broly"],"evidence":"Candidate only"},{"title":"One Piece","aliases":[],"characters":["Monkey D. Luffy","Roronoa Zoro","Nami","Sanji","Usopp","Tony Tony Chopper","Nico Robin","Franky","Brook","Jinbe","Trafalgar Law","Portgas D. Ace","Shanks","Boa Hancock","Buggy","Kaido"],"evidence":"Candidate only"},{"title":"Bleach","aliases":[],"characters":["Ichigo Kurosaki","Rukia Kuchiki","Orihime Inoue","Uryu Ishida","Renji Abarai","Sosuke Aizen","Byakuya Kuchiki","Kenpachi Zaraki","Kisuke Urahara","Yoruichi Shihoin"],"evidence":"Candidate only"},{"title":"Pokémon","aliases":["Pokemon","Pocket Monsters"],"characters":["Dragonite","Ash Ketchum","Pikachu","Misty","Brock","Jessie","James","Meowth","Charizard","Mewtwo","Dawn","Serena","Goh","Cynthia","Iris","May","Gary Oak","Squirtle","Bulbasaur","Eevee"],"evidence":"Screenshot inference; exact accepted answer unverified"},{"title":"Digimon Adventure","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Yu-Gi-Oh!","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Hunter x Hunter","aliases":["HxH","Hunter × Hunter"],"characters":["Gon Freecss","Killua Zoldyck","Kurapika","Leorio","Hisoka","Chrollo Lucilfer","Meruem","Neferpitou","Biscuit Krueger"],"evidence":"Candidate only"},{"title":"Death Note","aliases":[],"characters":["Light Yagami","L Lawliet","Ryuk","Misa Amane","Near","Mello","Rem","Soichiro Yagami"],"evidence":"Candidate only"},{"title":"Attack on Titan","aliases":["Shingeki no Kyojin","AOT"],"characters":["Eren Yeager","Mikasa Ackerman","Armin Arlert","Levi Ackerman","Erwin Smith","Hange Zoe","Reiner Braun","Annie Leonhart","Jean Kirstein","Sasha Blouse","Zeke Yeager"],"evidence":"Candidate only"},{"title":"Demon Slayer","aliases":["Kimetsu no Yaiba"],"characters":["Tanjiro Kamado","Nezuko Kamado","Zenitsu Agatsuma","Inosuke Hashibira","Giyu Tomioka","Shinobu Kocho","Kyojuro Rengoku","Tengen Uzui","Muzan Kibutsuji","Akaza","Doma"],"evidence":"Candidate only"},{"title":"Jujutsu Kaisen","aliases":["JJK"],"characters":["Yuji Itadori","Satoru Gojo","Megumi Fushiguro","Nobara Kugisaki","Ryomen Sukuna","Yuta Okkotsu","Suguru Geto","Maki Zenin","Toji Fushiguro","Kento Nanami","Mahito"],"evidence":"Candidate only"},{"title":"My Hero Academia","aliases":["Boku no Hero Academia","MHA"],"characters":["Izuku Midoriya","Deku","Katsuki Bakugo","Shoto Todoroki","All Might","Ochaco Uraraka","Shota Aizawa","Tomura Shigaraki","Himiko Toga","Dabi"],"evidence":"Candidate only"},{"title":"One Punch Man","aliases":[],"characters":["Saitama","Genos","Tatsumaki","Fubuki","Garou","King","Speed-o'-Sound Sonic","Bang"],"evidence":"Candidate only"},{"title":"Chainsaw Man","aliases":[],"characters":["Denji","Power","Makima","Aki Hayakawa","Pochita","Kobeni Higashiyama","Himeno","Reze"],"evidence":"Candidate only"},{"title":"Tokyo Ghoul","aliases":[],"characters":["Ken Kaneki","Touka Kirishima","Rize Kamishiro","Juuzou Suzuya","Hideyoshi Nagachika"],"evidence":"Candidate only"},{"title":"Tokyo Revengers","aliases":[],"characters":["Takemichi Hanagaki","Manjiro Sano","Mikey","Draken","Ken Ryuguji","Chifuyu Matsuno"],"evidence":"Candidate only"},{"title":"Black Clover","aliases":[],"characters":["Asta","Yuno","Noelle Silva","Yami Sukehiro","Julius Novachrono","Luck Voltia"],"evidence":"Candidate only"},{"title":"Fairy Tail","aliases":[],"characters":["Natsu Dragneel","Lucy Heartfilia","Erza Scarlet","Gray Fullbuster","Happy","Wendy Marvell","Jellal Fernandes"],"evidence":"Candidate only"},{"title":"Fullmetal Alchemist","aliases":[],"characters":["Edward Elric","Alphonse Elric","Roy Mustang","Winry Rockbell"],"evidence":"Candidate only"},{"title":"Fullmetal Alchemist: Brotherhood","aliases":["FMAB"],"characters":["Edward Elric","Alphonse Elric","Roy Mustang","Riza Hawkeye","Winry Rockbell","Ling Yao","Scar","Greed"],"evidence":"Candidate only"},{"title":"Sword Art Online","aliases":[],"characters":["Kirito","Asuna","Kazuto Kirigaya","Sinon","Leafa","Alice Zuberg"],"evidence":"Candidate only"},{"title":"JoJo's Bizarre Adventure","aliases":["JoJo","JJBA"],"characters":["Jonathan Joestar","Joseph Joestar","Jotaro Kujo","Josuke Higashikata","Giorno Giovanna","Jolyne Cujoh","Dio Brando","Bruno Bucciarati","Yoshikage Kira"],"evidence":"Candidate only"},{"title":"Spy x Family","aliases":["SPY×FAMILY"],"characters":["Anya Forger","Loid Forger","Yor Forger","Bond Forger","Damian Desmond","Becky Blackbell"],"evidence":"Candidate only"},{"title":"Solo Leveling","aliases":["Ore dake Level Up na Ken"],"characters":["Sung Jinwoo","Cha Hae-In","Igris","Beru","Yoo Jinho"],"evidence":"Candidate only"},{"title":"Dandadan","aliases":[],"characters":["Momo Ayase","Okarun","Ken Takakura","Turbo Granny","Aira Shiratori","Jiji"],"evidence":"Candidate only"},{"title":"Kaiju No. 8","aliases":[],"characters":["Kafka Hibino","Mina Ashiro","Reno Ichikawa","Kikoru Shinomiya","Soshiro Hoshina"],"evidence":"Candidate only"},{"title":"Blue Lock","aliases":[],"characters":["Yoichi Isagi","Meguru Bachira","Seishiro Nagi","Rin Itoshi","Hyoma Chigiri","Shoei Barou","Reo Mikage","Jinpachi Ego"],"evidence":"Candidate only"},{"title":"Haikyu!!","aliases":["Haikyuu","Haikyu"],"characters":["Shoyo Hinata","Tobio Kageyama","Kei Tsukishima","Toru Oikawa","Kenma Kozume","Kotaro Bokuto"],"evidence":"Candidate only"},{"title":"Kuroko's Basketball","aliases":[],"characters":["Tetsuya Kuroko","Taiga Kagami","Ryota Kise","Daiki Aomine","Seijuro Akashi"],"evidence":"Candidate only"},{"title":"Slam Dunk","aliases":[],"characters":["Hanamichi Sakuragi","Kaede Rukawa","Takenori Akagi"],"evidence":"Candidate only"},{"title":"The Seven Deadly Sins","aliases":["Nanatsu no Taizai"],"characters":["Meliodas","Ban","Diane","Escanor","Elizabeth Liones","Merlin","Gowther"],"evidence":"Candidate only"},{"title":"Fire Force","aliases":[],"characters":["Shinra Kusakabe","Arthur Boyle","Tamaki Kotatsu","Benimaru Shinmon"],"evidence":"Candidate only"},{"title":"Soul Eater","aliases":[],"characters":["Maka Albarn","Soul Evans","Death the Kid","Black Star","Tsubaki Nakatsukasa","Crona"],"evidence":"Candidate only"},{"title":"Mob Psycho 100","aliases":[],"characters":["Shigeo Kageyama","Mob","Arataka Reigen","Ritsu Kageyama","Dimple"],"evidence":"Candidate only"},{"title":"Dr. Stone","aliases":[],"characters":["Senku Ishigami","Taiju Oki","Yuzuriha Ogawa","Kohaku","Gen Asagiri","Tsukasa Shishio"],"evidence":"Candidate only"},{"title":"The Promised Neverland","aliases":[],"characters":["Emma","Norman","Ray","Isabella"],"evidence":"Candidate only"},{"title":"Assassination Classroom","aliases":[],"characters":["Koro-sensei","Nagisa Shiota","Karma Akabane","Kaede Kayano"],"evidence":"Candidate only"},{"title":"Akame ga Kill!","aliases":[],"characters":["Akame","Tatsumi","Esdeath","Mine","Leone"],"evidence":"Candidate only"},{"title":"Vinland Saga","aliases":[],"characters":["Thorfinn","Askeladd","Canute","Thorkell"],"evidence":"Candidate only"},{"title":"Berserk","aliases":[],"characters":["Guts","Griffith","Casca","Puck"],"evidence":"Candidate only"},{"title":"Code Geass","aliases":[],"characters":["Lelouch Lamperouge","C.C.","Suzaku Kururugi","Kallen Stadtfeld"],"evidence":"Candidate only"},{"title":"Cowboy Bebop","aliases":[],"characters":["Spike Spiegel","Jet Black","Faye Valentine","Edward Wong","Ein"],"evidence":"Candidate only"},{"title":"Neon Genesis Evangelion","aliases":[],"characters":["Shinji Ikari","Rei Ayanami","Asuka Langley","Misato Katsuragi","Kaworu Nagisa"],"evidence":"Candidate only"},{"title":"Gintama","aliases":[],"characters":["Gintoki Sakata","Kagura","Shinpachi Shimura","Toshiro Hijikata","Sogo Okita"],"evidence":"Candidate only"},{"title":"Inuyasha","aliases":[],"characters":["Inuyasha","Kagome Higurashi","Sesshomaru","Kikyo","Miroku","Sango"],"evidence":"Candidate only"},{"title":"Sailor Moon","aliases":[],"characters":["Usagi Tsukino","Ami Mizuno","Rei Hino","Makoto Kino","Minako Aino","Mamoru Chiba"],"evidence":"Candidate only"},{"title":"Cardcaptor Sakura","aliases":[],"characters":["Sakura Kinomoto","Syaoran Li","Tomoyo Daidouji","Keroberos"],"evidence":"Candidate only"},{"title":"Detective Conan","aliases":["Case Closed"],"characters":["Conan Edogawa","Shinichi Kudo","Ran Mouri","Ai Haibara","Kogoro Mouri"],"evidence":"Candidate only"},{"title":"Lupin the Third","aliases":[],"characters":["Arsene Lupin III","Daisuke Jigen","Goemon Ishikawa","Fujiko Mine"],"evidence":"Candidate only"},{"title":"Doraemon","aliases":[],"characters":["Doraemon","Nobita Nobi","Shizuka Minamoto","Gian","Suneo"],"evidence":"Candidate only"},{"title":"Crayon Shin-chan","aliases":[],"characters":["Shinnosuke Nohara","Misae Nohara","Hiroshi Nohara"],"evidence":"Candidate only"},{"title":"Fist of the North Star","aliases":[],"characters":["Kenshiro","Raoh","Toki"],"evidence":"Candidate only"},{"title":"Saint Seiya","aliases":[],"characters":["Pegasus Seiya","Dragon Shiryu","Cygnus Hyoga","Phoenix Ikki"],"evidence":"Candidate only"},{"title":"Yu Yu Hakusho","aliases":[],"characters":["Yusuke Urameshi","Kazuma Kuwabara","Kurama","Hiei","Toguro"],"evidence":"Candidate only"},{"title":"Rurouni Kenshin","aliases":[],"characters":["Kenshin Himura","Kaoru Kamiya","Sanosuke Sagara","Makoto Shishio"],"evidence":"Candidate only"},{"title":"Trigun","aliases":[],"characters":["Vash the Stampede","Nicholas D. Wolfwood","Meryl Stryfe"],"evidence":"Candidate only"},{"title":"Samurai Champloo","aliases":[],"characters":["Mugen","Jin","Fuu"],"evidence":"Candidate only"},{"title":"Black Butler","aliases":[],"characters":["Ciel Phantomhive","Sebastian Michaelis","Grell Sutcliff"],"evidence":"Candidate only"},{"title":"Noragami","aliases":[],"characters":["Yato","Hiyori Iki","Yukine"],"evidence":"Candidate only"},{"title":"Blue Exorcist","aliases":[],"characters":["Rin Okumura","Yukio Okumura","Shiemi Moriyama"],"evidence":"Candidate only"},{"title":"Seraph of the End","aliases":[],"characters":["Yuichiro Hyakuya","Mikaela Hyakuya","Shinoa Hiragi"],"evidence":"Candidate only"},{"title":"Bungo Stray Dogs","aliases":[],"characters":["Atsushi Nakajima","Osamu Dazai","Chuya Nakahara","Ryunosuke Akutagawa","Doppo Kunikida"],"evidence":"Candidate only"},{"title":"Durarara!!","aliases":[],"characters":["Izaya Orihara","Shizuo Heiwajima","Celty Sturluson","Mikado Ryugamine"],"evidence":"Candidate only"},{"title":"Psycho-Pass","aliases":[],"characters":["Akane Tsunemori","Shinya Kogami","Shogo Makishima"],"evidence":"Candidate only"},{"title":"Steins;Gate","aliases":[],"characters":["Rintaro Okabe","Kurisu Makise","Mayuri Shiina","Itaru Hashida"],"evidence":"Candidate only"},{"title":"Parasyte: The Maxim","aliases":[],"characters":["Shinichi Izumi","Migi","Satomi Murano"],"evidence":"Candidate only"},{"title":"Monster","aliases":[],"characters":["Kenzo Tenma","Johan Liebert","Nina Fortner"],"evidence":"Candidate only"},{"title":"Erased","aliases":["Boku dake ga Inai Machi"],"characters":["Satoru Fujinuma","Kayo Hinazuki"],"evidence":"Candidate only"},{"title":"Another","aliases":[],"characters":["Mei Misaki","Koichi Sakakibara"],"evidence":"Candidate only"},{"title":"Higurashi: When They Cry","aliases":[],"characters":["Keiichi Maebara","Rena Ryugu","Mion Sonozaki","Rika Furude"],"evidence":"Candidate only"},{"title":"Elfen Lied","aliases":[],"characters":["Lucy","Nyu","Kouta"],"evidence":"Candidate only"},{"title":"Devilman Crybaby","aliases":[],"characters":["Akira Fudo","Ryo Asuka","Miki Makimura"],"evidence":"Candidate only"},{"title":"Death Parade","aliases":[],"characters":["Decim","Chiyuki","Nona"],"evidence":"Candidate only"},{"title":"Terror in Resonance","aliases":[],"characters":["Nine","Twelve","Lisa Mishima"],"evidence":"Candidate only"},{"title":"Hellsing Ultimate","aliases":[],"characters":["Alucard","Seras Victoria","Integra Hellsing"],"evidence":"Candidate only"},{"title":"Claymore","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"D.Gray-man","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Magi: The Labyrinth of Magic","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"The Ancient Magus' Bride","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Fate/stay night","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Fate/Zero","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Fate/stay night: Unlimited Blade Works","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Re:Zero","aliases":["Re:Zero - Starting Life in Another World"],"characters":["Subaru Natsuki","Emilia","Rem","Ram","Beatrice","Echidna","Reinhard van Astrea"],"evidence":"Candidate only"},{"title":"Konosuba","aliases":["Kono Subarashii Sekai ni Shukufuku wo!"],"characters":["Kazuma Satou","Aqua","Megumin","Darkness","Wiz"],"evidence":"Candidate only"},{"title":"Overlord","aliases":[],"characters":["Ainz Ooal Gown","Albedo","Shalltear Bloodfallen","Demiurge"],"evidence":"Candidate only"},{"title":"That Time I Got Reincarnated as a Slime","aliases":["Tensei Shitara Slime Datta Ken","Tensura"],"characters":["Rimuru Tempest","Milim Nava","Benimaru","Shion","Diablo"],"evidence":"Candidate only"},{"title":"Mushoku Tensei","aliases":[],"characters":["Rudeus Greyrat","Roxy Migurdia","Eris Boreas Greyrat","Sylphiette"],"evidence":"Candidate only"},{"title":"No Game No Life","aliases":[],"characters":["Sora","Shiro","Jibril","Stephanie Dola"],"evidence":"Candidate only"},{"title":"The Rising of the Shield Hero","aliases":[],"characters":["Naofumi Iwatani","Raphtalia","Filo"],"evidence":"Candidate only"},{"title":"The Eminence in Shadow","aliases":[],"characters":["Cid Kagenou","Shadow","Alpha","Beta","Delta"],"evidence":"Candidate only"},{"title":"The Saga of Tanya the Evil","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Log Horizon","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"The Devil Is a Part-Timer!","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Cautious Hero","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Tsukimichi: Moonlit Fantasy","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Sword Art Online Alternative: Gun Gale Online","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Grimgar of Fantasy and Ash","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Is It Wrong to Try to Pick Up Girls in a Dungeon?","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Frieren: Beyond Journey's End","aliases":["Sousou no Frieren"],"characters":["Frieren","Fern","Stark","Himmel","Heiter","Eisen"],"evidence":"Candidate only"},{"title":"The Apothecary Diaries","aliases":["Kusuriya no Hitorigoto"],"characters":["Maomao","Jinshi","Gaoshun","Gyokuyou"],"evidence":"Candidate only"},{"title":"Delicious in Dungeon","aliases":["Dungeon Meshi"],"characters":["Laios Touden","Marcille Donato","Chilchuck Tims","Senshi","Falin Touden"],"evidence":"Candidate only"},{"title":"Made in Abyss","aliases":[],"characters":["Riko","Reg","Nanachi","Bondrewd"],"evidence":"Candidate only"},{"title":"To Your Eternity","aliases":[],"characters":["Fushi","March","Gugu","Tonari"],"evidence":"Candidate only"},{"title":"Land of the Lustrous","aliases":[],"characters":["Phosphophyllite","Cinnabar","Diamond","Bort"],"evidence":"Candidate only"},{"title":"Ranking of Kings","aliases":[],"characters":["Bojji","Kage","Daida","Hiling"],"evidence":"Candidate only"},{"title":"Dororo","aliases":[],"characters":["Hyakkimaru","Dororo"],"evidence":"Candidate only"},{"title":"Golden Kamuy","aliases":[],"characters":["Saichi Sugimoto","Asirpa","Yoshitake Shiraishi","Ogata Hyakunosuke"],"evidence":"Candidate only"},{"title":"Kingdom","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Hell's Paradise","aliases":[],"characters":["Gabimaru","Yamada Asaemon Sagiri","Yuzuriha"],"evidence":"Candidate only"},{"title":"Mashle: Magic and Muscles","aliases":[],"characters":["Mash Burnedead","Finn Ames","Lance Crown","Dot Barrett","Lemon Irvine"],"evidence":"Candidate only"},{"title":"Undead Unluck","aliases":[],"characters":["Andy","Fuuko Izumo","Juiz"],"evidence":"Candidate only"},{"title":"Shangri-La Frontier","aliases":[],"characters":["Sunraku","Rakuro Hizutome","Pencilgon","Oikatzo"],"evidence":"Candidate only"},{"title":"Wind Breaker","aliases":[],"characters":["Haruka Sakura","Hajime Umemiya","Hayato Suo"],"evidence":"Candidate only"},{"title":"Sakamoto Days","aliases":[],"characters":["Taro Sakamoto","Shin Asakura","Lu Shaotang","Nagumo"],"evidence":"Candidate only"},{"title":"Gachiakuta","aliases":[],"characters":["Rudo","Enjin","Zanka","Riyo"],"evidence":"Candidate only"},{"title":"Wistoria: Wand and Sword","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"The Elusive Samurai","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"World Trigger","aliases":[],"characters":["Osamu Mikumo","Yuma Kuga","Chika Amatori","Yuichi Jin"],"evidence":"Candidate only"},{"title":"Katekyo Hitman Reborn!","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Toriko","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Beelzebub","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Food Wars!","aliases":["Shokugeki no Soma"],"characters":["Soma Yukihira","Erina Nakiri","Megumi Tadokoro","Takumi Aldini"],"evidence":"Candidate only"},{"title":"Initial D","aliases":[],"characters":["Takumi Fujiwara","Keisuke Takahashi","Ryosuke Takahashi"],"evidence":"Candidate only"},{"title":"Hajime no Ippo","aliases":[],"characters":["Ippo Makunouchi","Mamoru Takamura","Ichiro Miyata"],"evidence":"Candidate only"},{"title":"Ace of Diamond","aliases":[],"characters":["Eijun Sawamura","Satoru Furuya","Kazuya Miyuki"],"evidence":"Candidate only"},{"title":"Free!","aliases":[],"characters":["Haruka Nanase","Makoto Tachibana","Rin Matsuoka"],"evidence":"Candidate only"},{"title":"Yuri!!! on Ice","aliases":[],"characters":["Yuri Katsuki","Victor Nikiforov","Yuri Plisetsky"],"evidence":"Candidate only"},{"title":"Sk8 the Infinity","aliases":[],"characters":["Reki Kyan","Langa Hasegawa","Adam"],"evidence":"Candidate only"},{"title":"Run with the Wind","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Ao Ashi","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Yowamushi Pedal","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Eyeshield 21","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Captain Tsubasa","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Chihayafuru","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Your Lie in April","aliases":[],"characters":["Kosei Arima","Kaori Miyazono","Tsubaki Sawabe"],"evidence":"Candidate only"},{"title":"Clannad","aliases":[],"characters":["Tomoya Okazaki","Nagisa Furukawa","Ushio Okazaki"],"evidence":"Candidate only"},{"title":"Toradora!","aliases":[],"characters":["Taiga Aisaka","Ryuji Takasu","Minori Kushieda"],"evidence":"Candidate only"},{"title":"Kaguya-sama: Love Is War","aliases":[],"characters":["Kaguya Shinomiya","Miyuki Shirogane","Chika Fujiwara","Yu Ishigami"],"evidence":"Candidate only"},{"title":"Horimiya","aliases":[],"characters":["Kyoko Hori","Izumi Miyamura"],"evidence":"Candidate only"},{"title":"Fruits Basket","aliases":[],"characters":["Tohru Honda","Kyo Sohma","Yuki Sohma","Shigure Sohma"],"evidence":"Candidate only"},{"title":"Kimi ni Todoke","aliases":[],"characters":["Sawako Kuronuma","Shota Kazehaya"],"evidence":"Candidate only"},{"title":"My Dress-Up Darling","aliases":[],"characters":["Marin Kitagawa","Wakana Gojo"],"evidence":"Candidate only"},{"title":"Rascal Does Not Dream of Bunny Girl Senpai","aliases":[],"characters":["Mai Sakurajima","Sakuta Azusagawa","Kaede Azusagawa"],"evidence":"Candidate only"},{"title":"The Quintessential Quintuplets","aliases":[],"characters":["Futaro Uesugi","Ichika Nakano","Nino Nakano","Miku Nakano","Yotsuba Nakano","Itsuki Nakano"],"evidence":"Candidate only"},{"title":"Rent-a-Girlfriend","aliases":[],"characters":["Kazuya Kinoshita","Chizuru Mizuhara","Mami Nanami","Ruka Sarashina"],"evidence":"Candidate only"},{"title":"Komi Can't Communicate","aliases":[],"characters":["Shoko Komi","Hitohito Tadano","Najimi Osana"],"evidence":"Candidate only"},{"title":"Don't Toy with Me, Miss Nagatoro","aliases":[],"characters":["Hayase Nagatoro","Naoto Hachioji"],"evidence":"Candidate only"},{"title":"My Teen Romantic Comedy SNAFU","aliases":[],"characters":["Hachiman Hikigaya","Yukino Yukinoshita","Yui Yuigahama"],"evidence":"Candidate only"},{"title":"Love, Chunibyo & Other Delusions","aliases":["Chuunibyou demo Koi ga Shitai!"],"characters":["Rikka Takanashi","Yuta Togashi","Sanae Dekomori","Shinka Nibutani"],"evidence":"Candidate only"},{"title":"K-On!","aliases":[],"characters":["Yui Hirasawa","Mio Akiyama","Ritsu Tainaka","Tsumugi Kotobuki","Azusa Nakano"],"evidence":"Candidate only"},{"title":"Bocchi the Rock!","aliases":[],"characters":["Hitori Gotoh","Nijika Ijichi","Ryo Yamada","Ikuyo Kita"],"evidence":"Candidate only"},{"title":"Lucky Star","aliases":[],"characters":["Konata Izumi","Kagami Hiiragi","Tsukasa Hiiragi"],"evidence":"Candidate only"},{"title":"Nichijou","aliases":[],"characters":["Yuuko Aioi","Mio Naganohara","Mai Minakami","Nano Shinonome"],"evidence":"Candidate only"},{"title":"Azumanga Daioh","aliases":[],"characters":["Chiyo Mihama","Ayumu Kasuga","Osaka","Sakaki"],"evidence":"Candidate only"},{"title":"The Melancholy of Haruhi Suzumiya","aliases":[],"characters":["Haruhi Suzumiya","Kyon","Yuki Nagato"],"evidence":"Candidate only"},{"title":"The Disastrous Life of Saiki K.","aliases":["Saiki Kusuo no Psi-nan","Saiki K","The Disastrous Life of Saiki K"],"characters":["Kusuo Saiki","Riki Nendo","Shun Kaido","Kokomi Teruhashi","Aren Kuboyasu","Kineshi Hairo","Chiyo Yumehara","Chisato Mera","Reita Toritsuka","Mikoto Aiura","Metori Saiko","Kusuke Saiki"],"evidence":"Candidate only"},{"title":"Grand Blue Dreaming","aliases":[],"characters":["Iori Kitahara","Kohei Imamura","Chisa Kotegawa"],"evidence":"Candidate only"},{"title":"Hinamatsuri","aliases":[],"characters":["Hina","Yoshifumi Nitta","Anzu"],"evidence":"Candidate only"},{"title":"Asobi Asobase","aliases":[],"characters":["Hanako Honda","Olivia","Kasumi Nomura"],"evidence":"Candidate only"},{"title":"Daily Lives of High School Boys","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Welcome to the NHK","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"March Comes in Like a Lion","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Violet Evergarden","aliases":[],"characters":["Violet Evergarden","Gilbert Bougainvillea","Claudia Hodgins"],"evidence":"Candidate only"},{"title":"Anohana","aliases":[],"characters":["Menma","Meiko Honma","Jinta Yadomi"],"evidence":"Candidate only"},{"title":"Angel Beats!","aliases":[],"characters":["Yuzuru Otonashi","Kanade Tachibana","Yuri Nakamura"],"evidence":"Candidate only"},{"title":"Charlotte","aliases":[],"characters":["Yu Otosaka","Nao Tomori"],"evidence":"Candidate only"},{"title":"Plastic Memories","aliases":[],"characters":["Isla","Tsukasa Mizugaki"],"evidence":"Candidate only"},{"title":"A Silent Voice","aliases":["Koe no Katachi"],"characters":["Shoya Ishida","Shoko Nishimiya"],"evidence":"Candidate only"},{"title":"Your Name","aliases":["Kimi no Na wa"],"characters":["Taki Tachibana","Mitsuha Miyamizu"],"evidence":"Candidate only"},{"title":"Weathering with You","aliases":[],"characters":["Hodaka Morishima","Hina Amano"],"evidence":"Candidate only"},{"title":"Suzume","aliases":[],"characters":["Suzume Iwato","Sota Munakata"],"evidence":"Candidate only"},{"title":"Spirited Away","aliases":[],"characters":["Chihiro Ogino","Haku","No-Face","Yubaba"],"evidence":"Candidate only"},{"title":"Howl's Moving Castle","aliases":[],"characters":["Howl Jenkins Pendragon","Sophie Hatter","Calcifer"],"evidence":"Candidate only"},{"title":"Princess Mononoke","aliases":[],"characters":["San","Ashitaka","Lady Eboshi"],"evidence":"Candidate only"},{"title":"My Neighbor Totoro","aliases":[],"characters":["Totoro","Satsuki Kusakabe","Mei Kusakabe"],"evidence":"Candidate only"},{"title":"Kiki's Delivery Service","aliases":[],"characters":["Kiki","Jiji","Tombo"],"evidence":"Candidate only"},{"title":"Ponyo","aliases":[],"characters":["Ponyo","Sosuke"],"evidence":"Candidate only"},{"title":"Grave of the Fireflies","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Akira","aliases":[],"characters":["Shotaro Kaneda","Tetsuo Shima"],"evidence":"Candidate only"},{"title":"Ghost in the Shell","aliases":[],"characters":["Motoko Kusanagi","Batou","Togusa"],"evidence":"Candidate only"},{"title":"Perfect Blue","aliases":[],"characters":["Mima Kirigoe","Rumi Hidaka"],"evidence":"Candidate only"},{"title":"Paprika","aliases":[],"characters":["Atsuko Chiba","Paprika"],"evidence":"Candidate only"},{"title":"Cyberpunk: Edgerunners","aliases":[],"characters":["David Martinez","Lucy Kushinada","Rebecca","Maine","Dorio","Kiwi","Pilar","Falco"],"evidence":"Candidate only"},{"title":"86 Eighty-Six","aliases":[],"characters":["Shinei Nouzen","Vladilena Milize"],"evidence":"Candidate only"},{"title":"Gurren Lagann","aliases":[],"characters":["Simon","Kamina","Yoko Littner","Nia Teppelin"],"evidence":"Candidate only"},{"title":"Kill la Kill","aliases":[],"characters":["Ryuko Matoi","Satsuki Kiryuin","Mako Mankanshoku","Senketsu"],"evidence":"Candidate only"},{"title":"Darling in the Franxx","aliases":[],"characters":["Zero Two","Hiro","Ichigo"],"evidence":"Candidate only"},{"title":"FLCL","aliases":[],"characters":["Haruko Haruhara","Naota Nandaba"],"evidence":"Candidate only"},{"title":"Puella Magi Madoka Magica","aliases":[],"characters":["Madoka Kaname","Homura Akemi","Sayaka Miki","Mami Tomoe","Kyubey"],"evidence":"Candidate only"},{"title":"Revolutionary Girl Utena","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Nana","aliases":[],"characters":["Nana Osaki","Nana Komatsu","Ren Honjo"],"evidence":"Candidate only"},{"title":"Paradise Kiss","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Beck: Mongolian Chop Squad","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Banana Fish","aliases":[],"characters":["Ash Lynx","Eiji Okumura"],"evidence":"Candidate only"},{"title":"Great Teacher Onizuka","aliases":[],"characters":["Eikichi Onizuka"],"evidence":"Candidate only"},{"title":"Odd Taxi","aliases":[],"characters":["Hiroshi Odokawa","Miho Shirakawa"],"evidence":"Candidate only"},{"title":"The Tatami Galaxy","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Mushishi","aliases":[],"characters":["Ginko"],"evidence":"Candidate only"},{"title":"Natsume's Book of Friends","aliases":[],"characters":["Takashi Natsume","Nyanko-sensei"],"evidence":"Candidate only"},{"title":"Kino's Journey","aliases":[],"characters":["Kino","Hermes"],"evidence":"Candidate only"},{"title":"Serial Experiments Lain","aliases":[],"characters":["Lain Iwakura"],"evidence":"Candidate only"},{"title":"Texhnolyze","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Ergo Proxy","aliases":[],"characters":["Re-l Mayer","Vincent Law","Pino"],"evidence":"Candidate only"},{"title":"Baccano!","aliases":[],"characters":["Isaac Dian","Miria Harvent","Firo Prochainezo"],"evidence":"Candidate only"},{"title":"Black Lagoon","aliases":[],"characters":["Revy","Rock","Dutch","Benny"],"evidence":"Candidate only"},{"title":"Dorohedoro","aliases":[],"characters":["Caiman","Nikaido","En","Shin","Noi"],"evidence":"Candidate only"},{"title":"FLCL Progressive","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Trigun Stampede","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Akudama Drive","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Pluto","aliases":[],"characters":["Gesicht","Atom","Uran"],"evidence":"Candidate only"},{"title":"Heavenly Delusion","aliases":[],"characters":["Maru","Kiruko"],"evidence":"Candidate only"},{"title":"Summer Time Rendering","aliases":[],"characters":["Shinpei Ajiro","Ushio Kofune"],"evidence":"Candidate only"},{"title":"Oshi no Ko","aliases":["My Star"],"characters":["Ai Hoshino","Aqua Hoshino","Ruby Hoshino","Kana Arima","Akane Kurokawa"],"evidence":"Candidate only"},{"title":"Lycoris Recoil","aliases":[],"characters":["Chisato Nishikigi","Takina Inoue"],"evidence":"Candidate only"},{"title":"Zom 100: Bucket List of the Dead","aliases":[],"characters":["Akira Tendo","Shizuka Mikazuki"],"evidence":"Candidate only"},{"title":"Call of the Night","aliases":[],"characters":["Nazuna Nanakusa","Ko Yamori"],"evidence":"Candidate only"},{"title":"The Case Study of Vanitas","aliases":[],"characters":["Vanitas","Noe Archiviste","Jeanne"],"evidence":"Candidate only"},{"title":"The Way of the Househusband","aliases":[],"characters":["Tatsu","Miku"],"evidence":"Candidate only"},{"title":"The 100 Girlfriends Who Really, Really, Really, Really, Really Love You","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Insomniacs After School","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Blue Box","aliases":[],"characters":["Taiki Inomata","Chinatsu Kano","Hina Chono"],"evidence":"Candidate only"},{"title":"A Sign of Affection","aliases":[],"characters":["Yuki Itose","Itsuomi Nagi"],"evidence":"Candidate only"},{"title":"Skip and Loafer","aliases":[],"characters":["Mitsumi Iwakura","Sousuke Shima"],"evidence":"Candidate only"},{"title":"Wotakoi: Love Is Hard for Otaku","aliases":[],"characters":["Narumi Momose","Hirotaka Nifuji"],"evidence":"Candidate only"},{"title":"Ouran High School Host Club","aliases":[],"characters":["Haruhi Fujioka","Tamaki Suoh","Kyoya Ootori"],"evidence":"Candidate only"},{"title":"Maid Sama!","aliases":[],"characters":["Misaki Ayuzawa","Takumi Usui"],"evidence":"Candidate only"},{"title":"Lovely Complex","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"School Rumble","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Rosario + Vampire","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Danganronpa: The Animation","aliases":[],"characters":["Makoto Naegi","Kyoko Kirigiri","Junko Enoshima","Monokuma"],"evidence":"Candidate only"},{"title":"High School DxD","aliases":[],"characters":["Issei Hyoudou","Rias Gremory","Akeno Himejima"],"evidence":"Candidate only"},{"title":"Highschool of the Dead","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Future Diary","aliases":[],"characters":["Yuno Gasai","Yukiteru Amano"],"evidence":"Candidate only"},{"title":"Deadman Wonderland","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Darwin's Game","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Tomodachi Game","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Classroom of the Elite","aliases":[],"characters":["Kiyotaka Ayanokoji","Suzune Horikita","Kei Karuizawa"],"evidence":"Candidate only"},{"title":"Kakegurui","aliases":[],"characters":["Yumeko Jabami","Mary Saotome","Kirari Momobami"],"evidence":"Candidate only"},{"title":"Talentless Nana","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"The God of High School","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Tower of God","aliases":[],"characters":["Twenty-Fifth Bam","Khun Aguero Agnis","Rak Wraithraiser","Rachel"],"evidence":"Candidate only"},{"title":"Noblesse","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Ajin: Demi-Human","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Inuyashiki","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Zatch Bell!","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Shaman King","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Medabots","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Beyblade","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Bakugan Battle Brawlers","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Little Witch Academia","aliases":[],"characters":["Atsuko Kagari","Akko","Lotte Jansson","Sucy Manbavaran","Diana Cavendish"],"evidence":"Candidate only"}]]==])
-- Candidate knowledge, not a claim about the game's locked roster.
local additions={
 ["Beastars"]={aliases={"BEASTARS"},characters={"Legoshi","Louis","Gohin","Gouhin","Haru","Juno","Jack","Bill","Riz","Melon","Gosha","Ibuki","Pina","Tem","Tao","Kibi","Aoba","Els"}},
 ["Jujutsu Kaisen"]={aliases={"JJK"},characters={"Panda","Choso","Aoi Todo","Toge Inumaki","Maki Zenin","Nanami Kento"}},
 ["Demon Slayer"]={aliases={"Kimetsu no Yaiba"},characters={"Kanae Kocho","Kanao Tsuyuri","Genya Shinazugawa","Muichiro Tokito","Mitsuri Kanroji","Obanai Iguro","Sanemi Shinazugawa","Gyomei Himejima"}},
 ["Kuroko's Basketball"]={aliases={"Kuroko no Basket","Kuroko no Basuke"},characters={"Tetsuya Kuroko","Taiga Kagami","Ryota Kise","Daiki Aomine","Seijuro Akashi","Shintaro Midorima","Atsushi Murasakibara","Satsuki Momoi"}},
 ["Komi Can't Communicate"]={aliases={"Komi-san wa Komyushou desu","Komi Can’t Communicate"},characters={"Shoko Komi","Hitohito Tadano","Najimi Osana","Shousuke Komi","Shosuke Komi","Ren Yamai","Omoharu Nakanaka","Himiko Agari"}},
}
for title,extra in pairs(additions) do
 local row=nil;for _,a in ipairs(db) do if a.title:lower()==title:lower() then row=a;break end end
 if not row then row={title=title,aliases={},characters={},evidence="Candidate only"};db[#db+1]=row end
 for field,values in pairs(extra) do local seen={};for _,v in ipairs(row[field]) do seen[v:lower()]=true end;for _,v in ipairs(values) do if not seen[v:lower()] then row[field][#row[field]+1]=v;seen[v:lower()]=true end end end
end


local old=parent:FindFirstChild("AnimeHubReference")
if old then old:Destroy() end
local env=_G
local memory=type(env.AnimeHubClues)=="table" and env.AnimeHubClues or {}
env.AnimeHubClues=memory
-- User-confirmed image references only. No guessed results or credentials on disk.
local confirmed=type(env.AnimeHubConfirmedV12)=="table" and env.AnimeHubConfirmedV12 or {}
env.AnimeHubConfirmedV12=confirmed
local referenceFile="AnimeHub_Confirmed_V12.json"
local function validKey(k) return type(k)=="string" and #k<=100 and (k:match("^%d+$") or k:match("^%d+:[%d%.%-]+,[%d%.%-]+,[%d%.%-]+,[%d%.%-]+$"))~=nil end
-- Local crash-resistant snapshots. Existing filenames and schema versions remain unchanged.
local storage={state={},lastAt=nil}
function storage.inspect(file,validate)
 local ok,raw=pcall(readfile,file)
 if not ok then
  if type(isfile)=="function" then local checked,exists=pcall(isfile,file);if checked and not exists then return nil,"missing" end end
  return nil,"unreadable"
 end
 local decoded,data=pcall(function() return Http:JSONDecode(raw) end)
 if type(raw)~="string" or not decoded or type(data)~="table" or not validate(data,raw) then return nil,"invalid" end
 return raw,"valid"
end
function storage.load(file,validate)
 if type(readfile)~="function" then return nil,"unavailable" end
 local main,ms=storage.inspect(file,validate)
 local backup,bs=storage.inspect(file..".bak",validate)
 if main then storage.state[file]="Main loaded";return main,"main" end
 if backup then storage.state[file]="Backup recovered";return backup,"backup" end
 -- Without isfile, a failed read cannot distinguish absence from an I/O failure.
 if ms=="missing" and bs=="missing" then return nil,"missing" end
 storage.state[file]="Unreadable files preserved";return nil,"blocked"
end
function storage.write(file,raw,validate)
 assert(type(readfile)=="function" and type(writefile)=="function","File storage unavailable")
 local data=Http:JSONDecode(raw);assert(validate(data,raw),"Snapshot validation failed")
 local main,ms=storage.inspect(file,validate)
 local backup,bs=storage.inspect(file..".bak",validate)
 assert(main or backup or (ms=="missing" and bs=="missing"),"Existing unreadable files preserved")
 local function put(path,value)
  writefile(path,value);assert(readfile(path)==value,"Snapshot readback mismatch")
 end
 -- Before changing the primary, establish a verified copy of its previous contents.
 if main and backup~=main then put(file..".bak",main);backup=main end
 if main~=raw then put(file,raw) end
 -- The verified primary is now safe while the second copy is refreshed.
 if backup~=raw then put(file..".bak",raw) end
 storage.state[file]="Both copies verified";storage.lastAt=os.time()
end
function storage.confirmed(d,raw)
 if #raw>1000000 then return false end
 local n=0
 for k,v in pairs(d) do
  n+=1
  if n>3000 or not validKey(k) or type(v)~="table" or type(v.anime)~="string" or #v.anime<1 or #v.anime>200 or type(v.character)~="string" or #v.character>160 then return false end
 end
 return true
end
local function loadConfirmed()
 if type(readfile)~="function" then return end
 local raw=storage.load(referenceFile,storage.confirmed)
 if not raw then return end
 local valid,data=pcall(function()return Http:JSONDecode(raw)end)
 if not valid or type(data)~="table" then return end
 local n=0
 for k,v in pairs(data) do
  if validKey(k) and type(v)=="table" and type(v.anime)=="string" and #v.anime>0 and #v.anime<=200 and type(v.character)=="string" and #v.character<=160 then
   confirmed[k]={anime=v.anime,character=v.character};n+=1;if n>=3000 then break end
  end
 end
end
loadConfirmed()
local function saveConfirmed()
 if type(writefile)~="function" then return "Session only (file storage unavailable)" end
 local ok=pcall(function()storage.write(referenceFile,Http:JSONEncode(confirmed),storage.confirmed)end)
 return ok and "Saved locally" or "Session only (file save failed)"
end
local function referenceCount() local n=0;for _ in pairs(confirmed) do n+=1 end;return n end
local function norm(s)
 s=tostring(s or ""):lower():gsub("é","e"):gsub("É","e"):gsub("×","x"):gsub("[^%w]","")
 return s
end
local function trim(s) return (s:gsub("^%s+",""):gsub("%s+$","")) end
local function id(s)
 s=trim(s)
 return s:match("^%d+$") or s:match("^rbxassetid://(%d+)$") or s:match("[?&]id=(%d+)")
end
local function new(c,p,t)
 local o=Instance.new(c);for k,v in pairs(t or {}) do o[k]=v end;o.Parent=p;return o
end
local C={bg=Color3.fromRGB(13,13,16),panel=Color3.fromRGB(25,23,29),edge=Color3.fromRGB(64,43,51),red=Color3.fromRGB(171,33,53),white=Color3.fromRGB(240,236,240),muted=Color3.fromRGB(166,158,168)}
local gui=new("ScreenGui",parent,{Name="AnimeHubReference",ResetOnSpawn=false,DisplayOrder=1001})
local frame=new("Frame",gui,{Size=UDim2.fromOffset(470,490),Position=UDim2.new(.5,-235,.5,-245),BackgroundColor3=C.bg,BorderSizePixel=0})
local scale=new("UIScale",frame,{Scale=1})
local function stroke(o,c) new("UIStroke",o,{Color=c or C.edge,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
stroke(frame,C.red)
local con={};local alive=true
local function bind(sig,fn) local c=sig:Connect(fn);con[#con+1]=c;return c end
local function text(p,t,x,y,w,h,size,color)
 return new("TextLabel",p,{Text=t,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),Font=Enum.Font.Code,TextSize=size or 13,TextColor3=color or C.white,TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1,TextWrapped=true})
end
local function button(p,t,x,y,w,h,fn)
 local b=new("TextButton",p,{Text=t,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=C.panel,TextColor3=C.white,Font=Enum.Font.Code,TextSize=13,BorderSizePixel=0});stroke(b);bind(b.Activated,fn);return b
end
local function field(p,placeholder,x,y,w,h)
 local b=new("TextBox",p,{Text="",PlaceholderText=placeholder,PlaceholderColor3=C.muted,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=C.panel,TextColor3=C.white,Font=Enum.Font.Code,TextSize=13,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left,BorderSizePixel=0});stroke(b);new("UIPadding",b,{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)});return b
end
local title=text(frame,"ANIMEHUB  /  V16.1",12,4,355,31,19);title.Active=true
local subtitle=text(frame,"REFERENCE & PRACTICE  //  NO EXTRA DOWNLOADS",12,35,446,20,11,C.muted)
local status=text(frame,"Ready",12,454,446,28,12,C.muted)
local restore=button(gui,"ANIMEHUB / OPEN",12,12,165,29,function() frame.Visible=true end);restore.Visible=false
local function open(v) frame.Visible=v;restore.Visible=not v end
bind(frame:GetPropertyChangedSignal("Visible"),function() restore.Visible=not frame.Visible end)
button(frame,"-",384,7,33,25,function() open(false) end)
local close=button(frame,"X",425,7,33,25,function() gui:Destroy() end);close.BackgroundColor3=C.red
local dragging,start,origin,touch=false,nil,nil,nil
local function clamp(x,y)
 local v=gui.AbsoluteSize;local s=frame.AbsoluteSize
 frame.Position=UDim2.fromOffset(math.clamp(x,0,math.max(0,v.X-s.X)),math.clamp(y,0,math.max(0,v.Y-s.Y)))
end
bind(title.InputBegan,function(i)
 if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
  dragging=true;touch=i.UserInputType==Enum.UserInputType.Touch and i or nil;start=Vector2.new(i.Position.X,i.Position.Y);origin=frame.AbsolutePosition-gui.AbsolutePosition
 end
end)
bind(UIS.InputChanged,function(i)
 if dragging and ((touch and i==touch) or (not touch and i.UserInputType==Enum.UserInputType.MouseMovement)) then
  local d=Vector2.new(i.Position.X,i.Position.Y)-start;clamp(origin.X+d.X,origin.Y+d.Y)
 end
end)
bind(UIS.InputEnded,function(i) if i==touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false;touch=nil end end)
local cam=workspace.CurrentCamera
local function fit()
 if cam then scale.Scale=math.max(.25,math.min(1,(cam.ViewportSize.X-20)/470,(cam.ViewportSize.Y-45)/490)) end
end
fit();if cam then bind(cam:GetPropertyChangedSignal("ViewportSize"),function() fit();local p=frame.AbsolutePosition-gui.AbsolutePosition;clamp(p.X,p.Y) end) end
local shortcuts={defaults={menu="RightShift",identify="F6",copy="F7",paste="F8"},keys={},buttons={},labels={menu="Menu",identify="Identify",copy="Copy",paste="Paste"},buffer="",candidate=nil}
for n,k in pairs(shortcuts.defaults) do shortcuts.keys[n]=Enum.KeyCode[k] end
local rebinding=nil
local tabs,pages={},{}
local function show(n)
 for k,p in pairs(pages) do p.Visible=k==n;tabs[k].BackgroundColor3=k==n and C.red or C.panel end
end
local names={"Auto","Lookup","Clues","Practice","Learning","Settings"}
for i,n in ipairs(names) do local name=n
 local p=new("Frame",frame,{Position=UDim2.fromOffset(12,98),Size=UDim2.fromOffset(446,348),BackgroundTransparency=1,Visible=false})
 pages[name]=p;tabs[name]=button(frame,name,12+(i-1)*75,60,71,30,function() show(name) end)
end
local function results(p,y,h)
 local sc=new("ScrollingFrame",p,{Position=UDim2.fromOffset(0,y),Size=UDim2.fromOffset(446,h),BackgroundColor3=C.panel,BorderSizePixel=0,ScrollBarThickness=4,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()});stroke(sc)
 local l=new("TextLabel",sc,{Size=UDim2.new(1,-14,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Text="",TextColor3=C.white,Font=Enum.Font.Code,TextSize=13,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top})
 new("UIPadding",sc,{PaddingLeft=UDim.new(0,6),PaddingTop=UDim.new(0,6)})
 return l,sc
end
local function exactTitle(s)
 local n=norm(s)
 if n=="" then return nil end
 for _,a in ipairs(db) do
  if norm(a.title)==n then return a end
  for _,v in ipairs(a.aliases) do if norm(v)==n then return a end end
 end
end
local function score(a,q)
 local n=norm(q);if n=="" then return 0 end
 local best=0
 local function check(v,exact,partial)
  local x=norm(v)
  if x==n then best=math.max(best,exact)
  elseif #n>=3 and x:find(n,1,true) then best=math.max(best,partial) end
 end
 check(a.title,100,50)
 for _,v in ipairs(a.aliases) do check(v,95,45) end
 for _,v in ipairs(a.characters) do check(v,90,35) end
 return best
end
local p=pages.Lookup
text(p,"Search anime titles, aliases or character names.",0,0,446,26,13,C.muted)
local query=field(p,"e.g. Dragonite, Gojo, JJK",0,31,446,34)
local out,scroll=results(p,76,272)
local catalogLookup=function() return {} end
local catalogState="Catalog loading"
local function search()
 local qs={}
 for s in query.Text:gmatch("[^,;]+") do if norm(s)~="" then qs[#qs+1]=trim(s) end end
 local hits={}
 for _,a in ipairs(db) do
  local total=0;local matched=0
  for _,q in ipairs(qs) do local v=score(a,q);if v>0 then matched+=1;total+=v end end
  if #qs==0 or matched>0 then hits[#hits+1]={a=a,score=total,matched=matched} end
 end
 table.sort(hits,function(a,b) if a.matched~=b.matched then return a.matched>b.matched end;if a.score~=b.score then return a.score>b.score end;return a.a.title<b.a.title end)
 local lines={tostring(#hits).." candidate matches (not probabilities)",""}
 for i=1,math.min(30,#hits) do
  local r=hits[i];local a=r.a
  lines[#lines+1]=a.title..(#qs>0 and "  ["..r.matched.."/"..#qs.." clues]" or "")
  if #a.aliases>0 then lines[#lines+1]="Aliases: "..table.concat(a.aliases,", ") end
  if #qs>0 then
   local matched={}
   for _,v in ipairs(a.characters) do for _,q in ipairs(qs) do if norm(v):find(norm(q),1,true) then matched[#matched+1]=v;break end end end
   if #matched>0 then lines[#lines+1]="Characters: "..table.concat(matched,", ") end
  end
  lines[#lines+1]=a.evidence;lines[#lines+1]=""
 end
 if #qs==1 then
  local more=catalogLookup(qs[1]);if #more>0 then lines[#lines+1]="OPEN CATALOG TITLE MATCHES";for _,name in ipairs(more) do lines[#lines+1]=name end end
  if #hits==0 and #more==0 then lines[#lines+1]="No known match. Try another clue or a shorter name." end
 elseif #hits==0 then lines[#lines+1]="No known match. Try another clue or a shorter name." end
 lines[#lines+1]="\n"..catalogState
 out.Text=table.concat(lines,"\n");scroll.CanvasPosition=Vector2.zero
end
bind(query:GetPropertyChangedSignal("Text"),search)
local c=pages.Clues
text(c,"Reference library: select a portrait in Auto or enter an asset ID. Confirm only after checking the answer in practice.",0,0,446,43,12,C.muted)
local asset=field(c,"Asset ID or sprite key",0,48,446,32)
local answer=field(c,"Confirmed anime title",0,86,446,32)
local charField=field(c,"Confirmed character (optional)",0,124,446,32)
local cout,cs=results(c,203,145)
local function refreshLibrary(msg)
 cout.Text=(msg or "Choose a visible portrait or enter an image ID.").."\n"..referenceCount().." manually confirmed references. No AI guess is saved automatically."
end
local function keyFromField() local k=trim(asset.Text);if validKey(k) then return k end;return id(k) end
button(c,"Lookup",0,164,141,32,function()
 local n=keyFromField();local v=n and confirmed[n]
 if v then answer.Text=v.anime;charField.Text=v.character;refreshLibrary("Confirmed: "..v.anime) else refreshLibrary("No confirmed reference.") end
end)
button(c,"Confirm & save",150,164,142,32,function()
 local n=keyFromField();local a=trim(answer.Text);local ch=trim(charField.Text)
 if not n or a=="" or #a>200 or #ch>160 then refreshLibrary("Enter a valid image key and verified anime title.");return end
 if not confirmed[n] and referenceCount()>=3000 then refreshLibrary("Reference library full.");return end
 local canonical=exactTitle(a);confirmed[n]={anime=canonical and canonical.title or a,character=ch}
 refreshLibrary(saveConfirmed()..": "..confirmed[n].anime)
end)
button(c,"Remove",301,164,145,32,function() local n=keyFromField();if n then confirmed[n]=nil end;refreshLibrary(saveConfirmed()) end)
refreshLibrary()
-- Automatic recognition of visible images in an authorized practice UI only.
local Marketplace=game:GetService("MarketplaceService")
local labels=type(env.AnimeHubLabelsV2)=="table" and env.AnimeHubLabelsV2 or {}
env.AnimeHubLabelsV2=labels
local auto=pages.Auto
local watching=true
local found={}
local signature=""
local cache={}
local pending={}
local queue={}
local queued={}
local activeAssets={}
local function viewport()
 local camera=workspace.CurrentCamera
 return camera and camera.ViewportSize or Vector2.new(1,1)
end
local function visibleRect(o)
 if not o.Visible or o:IsDescendantOf(gui) then return nil end
 local pos,sz=o.AbsolutePosition,o.AbsoluteSize
 local x1,y1,x2,y2=pos.X,pos.Y,pos.X+sz.X,pos.Y+sz.Y
 local a=o.Parent
 local screen=false
 while a and a~=parent do
  if a:IsA("GuiObject") then
   if not a.Visible or (a:IsA("CanvasGroup") and a.GroupTransparency>=.99) then return nil end
   if a.ClipsDescendants then
    local p,z=a.AbsolutePosition,a.AbsoluteSize
    x1=math.max(x1,p.X);y1=math.max(y1,p.Y);x2=math.min(x2,p.X+z.X);y2=math.min(y2,p.Y+z.Y)
   end
  elseif a:IsA("ScreenGui") then
   if not a.Enabled then return nil end
   screen=true
  end
  a=a.Parent
 end
 if not screen or a~=parent or x2-x1<18 or y2-y1<18 then return nil end
 return x1,y1,x2,y2
end
local function imageKey(o)
 local raw=tostring(o.Image)
 if raw=="" then return nil end
 local assetId=id(raw)
 local k=assetId or raw
 local a,b=o.ImageRectOffset,o.ImageRectSize
 if b.X>0 and b.Y>0 then k=k..":"..a.X..","..a.Y..","..b.X..","..b.Y end
 return k,assetId
end
-- Index exact names, reversed names, common aliases and unambiguous name tokens.
-- This is metadata recognition, not image classification.
local generic={}
for w in ("anime image images asset decal picture portrait character characters hard medium easy extreme icon thumbnail background screenshot frame card art render wallpaper texture png jpg jpeg webp test default copy edit new title name girl boy man woman face eyes power shadow light dark happy king queen rock mob ray nine twelve ten one two zero ash black white red blue green orange silver gold star dragon fairy soul fire love death hero hunter family school world master cloud saint fate time no the of and in on from season episode part final"):gmatch("%S+") do generic[w]=true end
local function words(s)
 s=tostring(s or ""):gsub("(%u)(%u%l)","%1 %2"):gsub("([a-z])([A-Z])","%1 %2"):gsub("(%a)(%d)","%1 %2"):gsub("(%d)(%a)","%1 %2"):lower()
 s=s:gsub("é","e"):gsub("ō","o"):gsub("ū","u"):gsub("ā","a"):gsub("ï","i"):gsub("×","x")
 return s:gsub("[^%w]+"," "):gsub("^%s+",""):gsub("%s+$","")
end
local function compact(s) return (words(s):gsub(" ","")) end
local function hasPhrase(h,n)
 return (" "..h.." "):find(" "..n.." ",1,true)~=nil
end
local function tokens(s)
 local t={};for w in s:gmatch("%S+") do t[#t+1]=w end;return t
end
local function useful(n)
 return #n>=3 and not generic[n] and not n:match("^%d+$")
end
local extras={
 ["Satoru Gojo"]={"Gojo","Gojou","Gojou Satoru"},
 ["Ryomen Sukuna"]={"Sukuna","Ryoumen Sukuna"},
 ["Izuku Midoriya"]={"Deku","Midoriya"},
 ["Katsuki Bakugo"]={"Bakugou","Kacchan"},
 ["Naruto Uzumaki"]={"Uzumaki Naruto","Naruto"},
 ["Sasuke Uchiha"]={"Uchiha Sasuke","Sasuke"},
 ["Hashirama Senju"]={"Senju Hashirama","Hashirama"},
 ["Monkey D. Luffy"]={"Luffy","Monkey D Luffy"},
 ["Roronoa Zoro"]={"Zoro","Roronoa Zolo"},
 ["Sung Jinwoo"]={"Jinwoo","Sung Jin Woo","Seong Jin U"},
 ["Eren Yeager"]={"Eren Jaeger","Eren"},
 ["Levi Ackerman"]={"Levi","Levi Ackermann"},
 ["Shoto Todoroki"]={"Shouto Todoroki","Todoroki"},
 ["Goku"]={"Son Goku","Kakarot"},
 ["L Lawliet"]={"Lawliet","L Lawliet"},
 ["Ash Ketchum"]={"Satoshi","Ash Ketchum"},
 ["Dragonite"]={"Kairyu","Dragonite"},
 ["Chika Fujiwara"]={"Fujiwara Chika","Chika"},
 ["Hitori Gotoh"]={"Hitori Goto","Bocchi"},
 ["Sosuke Aizen"]={"Sousuke Aizen","Aizen"},
 ["Tanjiro Kamado"]={"Tanjirou Kamado","Tanjiro"},
 ["Zenitsu Agatsuma"]={"Zenitsu"},
 ["Kyojuro Rengoku"]={"Kyoujurou Rengoku","Rengoku"},
 ["Osamu Dazai"]={"Dazai"},
 ["Ryuko Matoi"]={"Ryuuko Matoi","Ryuko"},
 ["Kiyotaka Ayanokoji"]={"Ayanokouji","Ayanokoji"},
 ["Ken Kaneki"]={"Kaneki"},
 ["Rintaro Okabe"]={"Rintarou Okabe","Okarin"},
 ["Aren Kuboyasu"]={"Kuboyasu Aren","Kuboyasu"},
 ["Kusuo Saiki"]={"Saiki Kusuo","Saiki"},
}
local entries={}
local tokenOwners={}
for _,a in ipairs(db) do
 local e={title=a.title,titles={},characters={}}
 local function addTitle(n)
  local x=words(n);if useful(x) then e.titles[#e.titles+1]=x end
 end
 addTitle(a.title);for _,alias in ipairs(a.aliases) do addTitle(alias) end
 for _,name in ipairs(a.characters) do
  local full=words(name)
  local ce={name=name,variants={},parts={}}
  local used={}
  local function add(v)
   local n=words(v)
   if useful(n) and not used[n] then used[n]=true;ce.variants[#ce.variants+1]=n end
  end
  add(full)
  local ts=tokens(full)
  if #ts>1 then
   local reverse={};for j=#ts,1,-1 do reverse[#reverse+1]=ts[j] end
   add(table.concat(reverse," "))
   for _,w in ipairs(ts) do
    if #w>=4 and useful(w) then
     ce.parts[#ce.parts+1]=w
     tokenOwners[w]=tokenOwners[w] or {};tokenOwners[w][a.title]=true
    end
   end
  end
  for _,alias in ipairs(extras[name] or {}) do add(alias) end
  e.characters[#e.characters+1]=ce
 end
 entries[#entries+1]=e
end
local function ownerCount(w)
 local n=0;for _ in pairs(tokenOwners[w] or {}) do n+=1 end;return n
end
local function match(h,hc,n)
 if h==n then return 12 end
 if hasPhrase(h,n) then return #n>=4 and 10 or 7 end
 -- Concatenated names such as SatoruGojo or dragonite01.
 local nc=compact(n)
 if #nc>=6 and hc==nc then return 11 end
 if #nc>=8 and hc:find(nc,1,true) then return 8 end
 return 0
end
local catalogNames={}
local catalogPrefix={}
local catalogCount=0
local function catalogAdd(name,title)
 local n=words(name)
 if #n<3 or generic[n] or n:match("^%d+$") then return end
 local list=catalogNames[n]
 if not list then list={};catalogNames[n]=list end
 for _,v in ipairs(list) do if v==title then return end end
 if #list<8 then list[#list+1]=title end
 if #n>=3 then
  local p=n:sub(1,3);local bucket=catalogPrefix[p]
  if not bucket then bucket={};catalogPrefix[p]=bucket end
  if #bucket<3000 then bucket[#bucket+1]={n,title} end
 end
end
catalogLookup=function(q)
 local n=words(q);local result,seen={},{}
 if #n<3 then return result end
 local function add(title) if not seen[title] and #result<20 then result[#result+1]=title;seen[title]=true end end
 for _,t in ipairs(catalogNames[n] or {}) do add(t) end
 if #result<20 then for _,item in ipairs(catalogPrefix[n:sub(1,3)] or {}) do if item[1]:sub(1,#n)==n then add(item[2]) end;if #result>=20 then break end end end
 return result
end
local function catalogInfer(h)
 local t=tokens(h);local best=0;local matches,seen={},{}
 for i=1,math.min(#t,32) do
  local phrase=""
  for j=i,math.min(#t,i+13,32) do
   phrase=phrase..(j==i and "" or " ")..t[j]
   if (#phrase>=8 and (j>i or #phrase>=10) or phrase==h and #phrase>=5) and not generic[phrase] then
    local names=catalogNames[phrase]
    if names and #names<=3 then
     local value=(j-i+1)*3+math.min(#phrase,30)/10+(phrase==h and 5 or 0)
     if value>best then matches={};seen={};best=value end
     if value==best then for _,title in ipairs(names) do if not seen[title] then matches[#matches+1]={anime=title,score=math.min(14,math.floor(value)),source="Open catalog title"};seen[title]=true end end end
    end
   end
  end
 end
 return matches
end
-- Verified series from the answer reveal in the user's completed practice recording.
-- Prefixes are the first 30 characters shown by V6, not inferred from generic names.
local recordedNames={
 ["assistant_bdd9a0215e8c1ee579c3"]={anime="Komi Can't Communicate",score=40,source="Recorded reference"},
 ["assistant_bc3752fc1d0e9ec5bec1"]={anime="Komi Can't Communicate",score=40,source="Recorded reference"},
 ["assistant_db763aa102f5b94ce8a1"]={anime="Komi Can't Communicate",character="Shousuke Komi",score=40,source="Recorded reference"},
 ["assistant_bc137dc756dec031dc13"]={anime="Komi Can't Communicate",character="Hitohito Tadano",score=40,source="Recorded reference"},
}
local function infer(raw)
 local prefix=tostring(raw or ""):lower():sub(1,30)
 local known=recordedNames[prefix]
 if known then return {known} end
 local h=words(raw);local hc=compact(raw)
 if h=="" then return {} end
 local foundMatches={}
 for _,e in ipairs(entries) do
  local titleScore=0
  for _,n in ipairs(e.titles) do titleScore=math.max(titleScore,match(h,hc,n)) end
  local best,character=0,nil
  for _,ce in ipairs(e.characters) do
   local q=0
   for _,n in ipairs(ce.variants) do
    local m=match(h,hc,n)
    if m>0 then
     if #n<4 and h~=n then m=0
     elseif n:find(" ",1,true) then m+=3
     else m-=1 end
    end
    q=math.max(q,m)
   end
   for _,w in ipairs(ce.parts) do
    if hasPhrase(h,w) then
     local owners=ownerCount(w)
     if owners<=2 then q=math.max(q,owners==1 and 7 or 5) end
    end
   end
   if q>best then best=q;character=ce.name end
  end
  if best>0 or titleScore>0 then
   local points=best+(titleScore>0 and titleScore+3 or 0)
   foundMatches[#foundMatches+1]={anime=e.title,character=character,score=points,source="Public asset name"}
  end
 end
 if #foundMatches==0 then foundMatches=catalogInfer(h) end
 table.sort(foundMatches,function(x,y) if x.score~=y.score then return x.score>y.score end;return x.anime<y.anime end)
 return foundMatches
end
-- External data is fetched once asynchronously; bundled lookup works without it.
-- Source: cedya77 and manami-project Anime Offline Database, ODbL 1.0 / DbCL 1.0.
local catalogURL="https://github.com/cedya77/anime-offline-database/releases/download/latest/anime-offline-database-minified.json"
task.spawn(function()
 local ok,data=pcall(function()
  local raw=game:HttpGet(catalogURL)
  assert(#raw<100000000,"Catalog response too large")
  return Http:JSONDecode(raw)
 end)
 if not ok or type(data)~="table" or type(data.data)~="table" then catalogState="Open catalog unavailable | bundled database active";if alive then search() end;return end
 for i,a in ipairs(data.data) do
  if not alive then return end
  if type(a)=="table" and type(a.title)=="string" and #a.title>0 and #a.title<500 then
   catalogCount+=1;catalogAdd(a.title,a.title)
   if type(a.synonyms)=="table" then for _,alias in ipairs(a.synonyms) do if type(alias)=="string" and #alias<500 then catalogAdd(alias,a.title) end end end
  end
  if i%100==0 then task.wait() end
 end
 catalogState=tostring(catalogCount).." open catalog entries loaded | ODbL 1.0"
 -- Re-run failed name matches now that the additional titles are indexed.
 for _,e in pairs(cache) do if e.ok then e.matches=infer(e.name) end end
 if alive then search() end
end)
local function queueAsset(n)
 if not n or queued[n] or pending[n] then return end
 local entry=cache[n]
 if entry and (entry.ok or os.clock()-entry.at<60) then return end
 if #queue>=12 then return end
 queue[#queue+1]=n;queued[n]=true
end
local function metadataWorker()
 while alive do
  local n=table.remove(queue,1)
  if n then queued[n]=nil end
  if n and activeAssets[n] then
   pending[n]=true
   local ok,info=pcall(function() return Marketplace:GetProductInfoAsync(tonumber(n),Enum.InfoType.Asset) end)
   if not ok then
    -- Older Roblox runtime fallback; ordinary documented API only.
    ok,info=pcall(function() return Marketplace:GetProductInfo(tonumber(n),Enum.InfoType.Asset) end)
   end
   local assetName=ok and type(info)=="table" and tostring(info.Name or "") or ""
   cache[n]={ok=assetName~="",at=os.clock(),name=assetName,matches=infer(assetName)}
   pending[n]=nil
   task.wait(.4)
  else task.wait(.5) end
 end
end
task.spawn(metadataWorker)
-- Small reference bank from the user's two gameplay screenshots, crop-only
-- spatial color signatures; not a trained character classifier.
local AssetService=game:GetService("AssetService")
local refs={
 {anime="Komi Can't Communicate",rgb="9abcbb866865855966ddddddbbbba9baaa87a87876dddfffa99866cbbfdddcc988eeefff556446878b99878446668988667446656a99435446557998777445877ba9446446557988877435445976656446446556654446444644544446446434"},
 {anime="Komi Can't Communicate",rgb="dcbbbb444545655656656877dcba99333545544755544645dbbccc766545baadba766433dbbedddbb544cbaedccccbbb989769baa766445779a9aeddbac659769a9a668669989a89edecbdedeededdeededcddcddcedcdedeedeedeededcedde"},
 {anime="Komi Can't Communicate",character="Shousuke Komi",rgb="44543433433433443443565643443443443443443443443543464554486798875676643499acbafedfedfedfededca9adeedddbaafedfededc77889ddbcccc99aecbecbecbdefeffb67988cbbfedfdcdcbaa9888555555445555555445555555"},
 {anime="Komi Can't Communicate",character="Hitohito Tadano",rgb="555cba666777777ba9556455baadccdcceccedcdddccc667eeeeefeeefddfedfeffefeddedceddeddfdcfdcfdcfdddcb566dcbfdcfdcfdcfdccbb577345788eddedcedceddabb366446aabeeeb89967ededdd568878a9aedebaa857eeeccc557"},
 {anime="The Disastrous Life of Saiki K.",character="Aren Kuboyasu",rgb="767647646636636636636647646636646545545646636647435535ba9fdbfdba98545535645766ba9dbacbaba9a98535877aa9ecbdcacbacbacbaa889b98a9cbaedbecbfdbba86984b94a8487a98cb97884987b9498387387465666787a98ba9"},
 {anime="Naruto Shippuden",rgb="79a667667667667667667789667667667667667667667667667667666766866766667667667666866866b87a76667667556556755a76b77866555455344766eb9eb9eb9eb9334334789666b98da9da9987233456dddcccaaaa88a88677245355"},
 {anime="Naruto Shippuden",rgb="543654654654654654463242aabbbcccccccbbcaab242232aaabaacbabaabaaa99232232a88db9db9dbadb9987232353766db9da9db9ca9332222233888a87ca8ca8865666aaa222dcbca9b98b97a87ccc888233dddcbaca9ba9dccddd666bbb"},
 {anime="Naruto Shippuden",character="Hashirama Senju",rgb="48c8ad9bd58c58c579888aaa7ad58c58c58c46899bbaaa999bd69d58c58c58c68bb87c9868a679468456345445c97c97233344456457645544865c97222223333222533633522322233222333555645533433223343433533534433434434434"},
 {anime="Naruto Shippuden",character="Naruto Uzumaki",rgb="cb5984a95a95a84dc5dc5cb5765bbca9a99aa98764984a84655877877888766655765876975a87da9da9a87a75c86889dbaebaebaebaebaebab9978aca9ebada9da9ebab9879979a544c98da9da9b8843389a89a112212433333112112544777"},
 {anime="Pokémon",rgb="877a76765654655644877766433865a87b99ba9cbaba9977755976b98cbaa99cbacba977766866a87ca9cbacbaba9866766765876b98ba9ba9977745a98aa9b99ba9987877668668cbaba9bbbcbbcbaaaa668556baabbbccbcccbbbbbbaaa679"},
 {anime="Pokémon",character="Dragonite",rgb="69d58d58d79da99cb9dcbcbd89d89d9aebbeb9a955d96cbadb9ca9badbadbadd98ca8caaeb8eb6da7db7ecbedbedaeb7ebccbbbbaedbeeceecec9da6dbbedbecbdcbedbedbec9ea6ca8ca9ca9ca9ca9ca9c96c85b97ba8ba8ba8ba8ba8b85b85"},
}
for _,ref in ipairs(refs) do
 ref.values={}
 for c in ref.rgb:gmatch(".") do ref.values[#ref.values+1]=tonumber(c,16) end
 assert(#ref.values==192,"Invalid reference signature")
end
local visualCache,visualPending,visualQueue,visualQueued={},{},{},{}
local visualProgress={}
local portraitPayloads={}
local jointReview=nil
local reviewBusy=false
local identifyNext=false
local learningMode={enabled=true,file="AnimeHub_Learned_V148.json",entries={},count=0,rounds=0,dry=0,sessionNew=0,sessionRounds=0,notice="Ready for authorized solo practice.",storage="Not loaded",lastCommit="",lastCommitAt=0,candidate="",stableAt=0,canWrite=true}
function learningMode.lookup(k)
 local e=learningMode.entries[k]
 if e and type(e.anime)=="string" and norm(e.anime)~="" and type(e.alternatives)=="table" and #e.alternatives==0 then return e end
 return nil
end
learningMode.tierTargets={easy=57,medium=49,hard=29,otaku=28}
learningMode.perf={objects={},dirty=true,refreshAt=0,indexAt=0,active=false,renderAt=0}
function learningMode.perfRelevant(o)
 return o:IsA("TextBox") or o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("ImageLabel") or o:IsA("ImageButton")
end
function learningMode.perfObjects()
 local p=learningMode.perf
 local now=os.clock()
 if p.dirty or now>=p.refreshAt then
  local list={}
  for _,o in ipairs(parent:GetDescendants()) do
   if learningMode.perfRelevant(o) and not o:IsDescendantOf(gui) then list[#list+1]=o end
  end
  p.objects=list;p.dirty=false;p.refreshAt=now+5
 end
 return p.objects
end
bind(parent.DescendantAdded,function(o)
 if learningMode.perfRelevant(o) and not o:IsDescendantOf(gui) then learningMode.perf.dirty=true end
end)
bind(parent.DescendantRemoving,function(o)
 if learningMode.perfRelevant(o) and not o:IsDescendantOf(gui) then learningMode.perf.dirty=true end
end)
learningMode.index={counts={easy=52,medium=20,hard=4,otaku=0},file="AnimeHub_IndexProgress_V151.json",source="Initial counts supplied by player",candidate="",stableAt=0,writable=true}
function storage.index(d,raw)
 if #raw>16000 or d.version~=1 or type(d.counts)~="table" then return false end
 for t,max in pairs(learningMode.tierTargets) do
  local n=d.counts[t];if type(n)~="number" or n<0 or n>max or n%1~=0 then return false end
 end
 return true
end
function learningMode.indexLoad()
 local p=learningMode.index
 if type(readfile)~="function" or type(writefile)~="function" then p.writable=false;p.source=p.source.." (session only)";return end
 local raw,source=storage.load(p.file,storage.index)
 if not raw then
  if source~="missing" then p.writable=false;p.source=p.source.." (existing files unreadable)" end
  return
 end
 if type(raw)~="string" or #raw>16000 then p.writable=false;return end
 local parsed,data=pcall(function()return Http:JSONDecode(raw)end)
 if not parsed or type(data)~="table" or data.version~=1 or type(data.counts)~="table" then p.writable=false;return end
 for t,max in pairs(learningMode.tierTargets) do
  local n=data.counts[t]
  if type(n)~="number" or n<0 or n>max or n%1~=0 then p.writable=false;return end
 end
 p.counts=data.counts;p.source=source=="backup" and "Recovered game Index backup" or "Last saved game Index snapshot"
end
function learningMode.indexSave()
 local p=learningMode.index
 if not p.writable then return false end
 local ok=pcall(function()
  local raw=Http:JSONEncode({version=1,counts=p.counts})
  storage.write(p.file,raw,storage.index)
 end)
 return ok
end
function learningMode.indexObserve(all)
 local p=learningMode.index
 local labels,heading,ratioCount={},false,0
 for _,o in ipairs(all) do
  if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.TextTransparency<.95 then
   local s=tostring(o.Text or "")
   local low=s:lower()
   local ratio=s:find("%d+%s*/%s*%d+")~=nil
   if ratio or low:find("index",1,true) or low:find("easy",1,true) or low:find("medium",1,true) or low:find("hard",1,true) or low:find("otaku",1,true) then
    if visibleRect(o) then
     local w=words(s)
     if w=="index" or w=="anime index" or w=="anime series index" then heading=true end
     if ratio then ratioCount+=1 end
     labels[#labels+1]={o=o,s=s,w=w}
    end
   end
  end
 end
 if not heading or ratioCount<4 then p.candidate="";return end
 local observed,ambiguous={},false
 local function accept(t,n,d)
  n,d=tonumber(n),tonumber(d)
  if d~=learningMode.tierTargets[t] or not n or n<0 or n>d or n%1~=0 then return end
  if observed[t]~=nil and observed[t]~=n then ambiguous=true else observed[t]=n end
 end
 for _,a in ipairs(labels) do
  for t in pairs(learningMode.tierTargets) do
   if hasPhrase(a.w,t) then
    for n,d in a.s:gmatch("(%d+)%s*/%s*(%d+)") do accept(t,n,d) end
    if a.w==t then
     local scope=a.o.Parent
     for depth=1,3 do
      if not scope or scope==parent or scope:IsA("ScreenGui") then break end
      local tierSet,ratios={},{}
      for _,b in ipairs(labels) do
       if b.o:IsDescendantOf(scope) then
        for other in pairs(learningMode.tierTargets) do if hasPhrase(b.w,other) then tierSet[other]=true end end
        for n,d in b.s:gmatch("(%d+)%s*/%s*(%d+)") do ratios[n.."/"..d]={n,d} end
       end
      end
      local tc,rc=0,0;local ratio
      for _ in pairs(tierSet) do tc+=1 end
      for _,x in pairs(ratios) do rc+=1;ratio=x end
      if tc>1 then break end
      if tc==1 and tierSet[t] and rc==1 then accept(t,ratio[1],ratio[2]);break end
      scope=scope.Parent
     end
    end
   end
  end
 end
 if ambiguous then p.candidate="";return end
 local sig={}
 for _,t in ipairs({"easy","medium","hard","otaku"}) do
  if observed[t]==nil then p.candidate="";return end
  sig[#sig+1]=t..":"..observed[t]
 end
 sig=table.concat(sig,"|")
 if sig~=p.candidate then p.candidate=sig;p.stableAt=os.clock();return end
 if os.clock()-p.stableAt<.35 then return end
 local changed=false
 for t,n in pairs(observed) do if p.counts[t]~=n then changed=true end end
 if changed or not p.synced then
  p.counts=observed;p.synced=true
  local saved=learningMode.indexSave()
  p.source=saved and "Synced from visible game Index; saved" or "Synced from visible game Index; session only"
  learningMode.render()
 end
end
learningMode.replay={armed=false,attempted=false,state="Replay test off",readyAt=nil}
function learningMode.privateSolo()
 local ok,privateId,owner=pcall(function() return game.PrivateServerId,game.PrivateServerOwnerId end)
 return ok and type(privateId)=="string" and privateId~="" and type(owner)=="number" and owner>0 and #Players:GetPlayers()==1
end
local autoMode={allowed=false,enabled=false,seen={},stableAt=0,button=nil,sentAt={},cooldownUntil=0,lastError="",stopReason=""}
function autoMode.failure(problem,stageName)
 local msg=tostring(problem or "Unknown recognition failure"):sub(1,160)
 local lower=string.lower(msg)
 autoMode.lastError=msg
 -- Do not retry an already submitted image. Provider quota/authentication failures stop auto.
 if lower:find("usage limit",1,true) or lower:find("17728",1,true) or lower:find("unauthorized",1,true) or lower:find("forbidden",1,true) or lower:find("http 401",1,true) or lower:find("http 403",1,true) or lower:find("http 429",1,true) then
  autoMode.enabled=false;autoMode.stopReason=msg;return
 end
 if lower:find("recognition limit; retry later",1,true) or lower:find("cooling down",1,true) or lower:find("service busy",1,true) or lower:find("service overloaded",1,true) or lower:find("http 503",1,true) or lower:find("17731",1,true) or lower:find("17702",1,true) then
  autoMode.cooldownUntil=math.max(autoMode.cooldownUntil,os.clock()+65);return
 end
 if stageName=="PNG encoding" or lower:find("unsupported image",1,true) or lower:find("image too large",1,true) then return end
 if stageName=="AnimeTrace network" or lower:find("timed out",1,true) or lower:find("timeout",1,true) or lower:find("transport unavailable",1,true) or lower:find("http 502",1,true) or lower:find("http 504",1,true) or lower:find("internal error",1,true) then
  autoMode.cooldownUntil=math.max(autoMode.cooldownUntil,os.clock()+15);return
 end
 autoMode.enabled=false;autoMode.stopReason=msg
end
local function availablePortraitSlots()
 local now=os.clock()
 while autoMode.sentAt[1] and now-autoMode.sentAt[1]>=60 do table.remove(autoMode.sentAt,1) end
 return math.max(0,8-#autoMode.sentAt)
end
local function visibleKey(k)
 for _,f in ipairs(found) do if f.key==k then return true end end
 return false
end
local translationFile="AnimeHub_English_V14.json"
local translations={}
local function pairKey(p) return p.anime.."\t"..p.character end
local function validPair(p) return type(p)=="table" and type(p.anime)=="string" and #p.anime>0 and #p.anime<=600 and type(p.character)=="string" and #p.character>0 and #p.character<=480 end
function storage.translations(d,raw)
 if #raw>1000000 or #d>1500 then return false end
 for k,p in pairs(d) do if type(k)~="number" or k%1~=0 or k<1 or k>#d or not validPair(p) or not validPair(p.source) then return false end end
 return true
end
do
 if type(readfile)=="function" then
  local raw=storage.load(translationFile,storage.translations)
  if raw then
   local decoded,list=pcall(function()return Http:JSONDecode(raw)end)
   if decoded and type(list)=="table" then
    for i,p in ipairs(list) do
     if i>1500 then break end
     if validPair(p) and validPair(p.source) then translations[pairKey(p.source)]=p end
    end
   end
  end
 end
end
local function persistTranslations()
 if type(writefile)~="function" then return false end
 return pcall(function()
  local list={}
  for _,p in pairs(translations) do if #list>=1500 then break end;list[#list+1]=p end
  storage.write(translationFile,Http:JSONEncode(list),storage.translations)
 end)
end
-- Exact title translations, independent of recognition.
local englishTitles={
 ["咒术回战"]="Jujutsu Kaisen",["咒術迴戰"]="Jujutsu Kaisen",["呪術廻戦"]="Jujutsu Kaisen",
 ["鬼灭之刃"]="Demon Slayer",["鬼滅之刃"]="Demon Slayer",["鬼滅の刃"]="Demon Slayer",
 ["火影忍者"]="Naruto",["火影忍者疾风传"]="Naruto Shippuden",["火影忍者疾風傳"]="Naruto Shippuden",
 ["海贼王"]="One Piece",["航海王"]="One Piece",["ワンピース"]="One Piece",
 ["进击的巨人"]="Attack on Titan",["進撃の巨人"]="Attack on Titan",["進擊的巨人"]="Attack on Titan",
 ["死亡笔记"]="Death Note",["死亡筆記"]="Death Note",["デスノート"]="Death Note",
 ["龙珠"]="Dragon Ball",["七龍珠"]="Dragon Ball",["ドラゴンボール"]="Dragon Ball",["龙珠Z"]="Dragon Ball Z",["ドラゴンボールZ"]="Dragon Ball Z",
 ["死神"]="Bleach",["我的英雄学院"]="My Hero Academia",["僕のヒーローアカデミア"]="My Hero Academia",
 ["一拳超人"]="One Punch Man",["ワンパンマン"]="One Punch Man",["电锯人"]="Chainsaw Man",["チェンソーマン"]="Chainsaw Man",
 ["东京喰种"]="Tokyo Ghoul",["東京喰種"]="Tokyo Ghoul",["全职猎人"]="Hunter x Hunter",["全職獵人"]="Hunter x Hunter",
 ["黑色五叶草"]="Black Clover",["ブラッククローバー"]="Black Clover",["妖精的尾巴"]="Fairy Tail",
 ["钢之炼金术师"]="Fullmetal Alchemist",["鋼の錬金術師"]="Fullmetal Alchemist",["钢之炼金术师FA"]="Fullmetal Alchemist: Brotherhood",
 ["刀剑神域"]="Sword Art Online",["ソードアート・オンライン"]="Sword Art Online",
 ["JOJO的奇妙冒险"]="JoJo's Bizarre Adventure",["JOJO的奇妙冒險"]="JoJo's Bizarre Adventure",["ジョジョの奇妙な冒険"]="JoJo's Bizarre Adventure",
 ["间谍过家家"]="Spy x Family",["間諜家家酒"]="Spy x Family",
 ["蓝色监狱"]="Blue Lock",["ブルーロック"]="Blue Lock",["排球少年"]="Haikyu!!",["ハイキュー!!"]="Haikyu!!",
 ["黑子的篮球"]="Kuroko's Basketball",["黒子のバスケ"]="Kuroko's Basketball",["动物狂想曲"]="Beastars",
 ["齐木楠雄的灾难"]="The Disastrous Life of Saiki K.",["斉木楠雄のΨ難"]="The Disastrous Life of Saiki K.",
 ["古见同学有交流障碍症"]="Komi Can't Communicate",["古見さんは、コミュ症です。"]="Komi Can't Communicate",
 ["灵能百分百"]="Mob Psycho 100",["モブサイコ100"]="Mob Psycho 100",
 ["石纪元"]="Dr. Stone",["暗杀教室"]="Assassination Classroom",["暗殺教室"]="Assassination Classroom",
 ["约定的梦幻岛"]="The Promised Neverland",["約束のネバーランド"]="The Promised Neverland",
 ["文豪野犬"]="Bungo Stray Dogs",["文豪ストレイドッグス"]="Bungo Stray Dogs",
 ["东京复仇者"]="Tokyo Revengers",["東京リベンジャーズ"]="Tokyo Revengers",
 ["七大罪"]="The Seven Deadly Sins",["七つの大罪"]="The Seven Deadly Sins",
 ["炎炎消防队"]="Fire Force",["炎炎ノ消防隊"]="Fire Force",["噬魂师"]="Soul Eater",["ソウルイーター"]="Soul Eater",
 ["赛博朋克：边缘行者"]="Cyberpunk: Edgerunners",["サイバーパンク エッジランナーズ"]="Cyberpunk: Edgerunners",
 ["我独自升级"]="Solo Leveling",["俺だけレベルアップな件"]="Solo Leveling",
 ["葬送的芙莉莲"]="Frieren: Beyond Journey's End",["葬送のフリーレン"]="Frieren: Beyond Journey's End",
 ["药屋少女的呢喃"]="The Apothecary Diaries",["薬屋のひとりごと"]="The Apothecary Diaries",
 ["怪兽8号"]="Kaiju No. 8",["怪獣8号"]="Kaiju No. 8",["胆大党"]="Dandadan",["ダンダダン"]="Dandadan",
 ["孤独摇滚"]="Bocchi the Rock!",["ぼっち・ざ・ろっく！"]="Bocchi the Rock!"
}
local learnedTitles={}
local function learnTitle(t)
 if validPair(t) and validPair(t.source) then
  local k=t.source.anime
  if learnedTitles[k]==nil then learnedTitles[k]=t.anime
  elseif learnedTitles[k]~=t.anime then learnedTitles[k]=false end
 end
end
for _,t in pairs(translations) do learnTitle(t) end
local function asciiName(s) return type(s)=="string" and s~="" and not s:find("[\128-\255]") end
local function resolveTitle(p)
 local t=translations[pairKey(p)]
 if t then return t.anime end
 return englishTitles[p.anime] or learnedTitles[p.anime] or (asciiName(p.anime) and p.anime or nil)
end
local recognitionFile="AnimeHub_RecentMatches_V14.json"
local recent={}
local function restoreMatch(k,v)
 if not validKey(k) or type(v)~="table" or type(v.raw)~="table" or #v.raw<1 then return end
 local list={}
 for _,p in ipairs(v.raw) do if validPair(p) and #list<3 then list[#list+1]={anime=p.anime,character=p.character} end end
 if #list>0 then
  local e={trace=true,raw=list,uncertain=v.uncertain~=false,state="Saved AnimeTrace match",timing=0}
  visualCache[k]=e
  recent[k]={raw=list,uncertain=e.uncertain,at=tonumber(v.at) or 0}
 end
end
function storage.recognition(d,raw)
 if #raw>1000000 then return false end
 local n=0
 for k,v in pairs(d) do
  n+=1
  if n>250 or not validKey(k) or type(v)~="table" or type(v.raw)~="table" or #v.raw<1 or #v.raw>3 then return false end
  for _,p in ipairs(v.raw) do if not validPair(p) then return false end end
 end
 return true
end
do
 if type(readfile)=="function" then
  local raw=storage.load(recognitionFile,storage.recognition)
  if raw then
   local decoded,data=pcall(function()return Http:JSONDecode(raw)end)
   if decoded and type(data)=="table" then
    local n=0
    for k,v in pairs(data) do restoreMatch(k,v);n+=1;if n>=250 then break end end
   end
  end
 end
end
local function persistRecent()
 if type(writefile)~="function" then return false end
 return pcall(function()
  local keys={}
  for k,v in pairs(recent) do keys[#keys+1]=k end
  table.sort(keys,function(a,b) return recent[a].at>recent[b].at end)
  local out={}
  for i=1,math.min(250,#keys) do out[keys[i]]=recent[keys[i]] end
  storage.write(recognitionFile,Http:JSONEncode(out),storage.recognition)
  for i=251,#keys do recent[keys[i]]=nil end
 end)
end
local function materialize(v)
 if not v or not v.trace then return end
 v.matches={}
 for i,p in ipairs(v.raw) do
  local t=translations[pairKey(p)]
  local title=resolveTitle(p)
  local char=t and t.character or p.character
  local characterEnglish=t~=nil or asciiName(p.character)
  v.matches[#v.matches+1]={anime=title or p.anime,character=char,originalAnime=p.anime,originalCharacter=p.character,translated=characterEnglish and title~=nil,titleEnglish=title~=nil,score=i==1 and 45 or 15,source="AnimeTrace",certainty=(v.uncertain or i>1) and "low" or "medium",provider="AnimeTrace",rank=i}
 end
end
local function stage(f,msg) local p=visualProgress[f.key];if p then p.message=msg end end
-- Private session configuration. Optional local credential storage is handled in Settings, never GitHub.
local relay={url="",token="",enabled=false,generation=0,used=0,limit=100,state="AI relay not configured"}
local function relayRequest(path,method,data)
 local options={Url=relay.url..path,Method=method,Headers={Authorization="Bearer "..relay.token,["Content-Type"]="application/json"}}
 if data then options.Body=Http:JSONEncode(data) end
 local ok,response=pcall(function() return Http:RequestAsync(options) end)
 -- An authorized host may expose a standard HTTP request function.
 if not ok then
  local transport=request or http_request
  if type(transport)=="function" then ok,response=pcall(transport,options) end
 end
 if not ok or type(response)~="table" then return nil,"HTTP transport unavailable" end
 local code=response.StatusCode or response.Status or 0
 local parsed,body=pcall(function() return Http:JSONDecode(response.Body) end)
 if not parsed or type(body)~="table" then return nil,"Invalid relay response (HTTP "..tostring(code)..")" end
 if code~=200 or body.error then return nil,tostring(body.error or ("HTTP "..code)) end
 return body
end
-- Independent, bounded text-only translation queue. Recognition never waits for it.
local textWork={queue={},pending={},attempted={},sentAt={},busy=false,lastMs=0,status="",generation=0}
local function enqueueTranslation(p,manual)
 if textWork.generation~=relay.generation then
  table.clear(textWork.queue);table.clear(textWork.pending);table.clear(textWork.attempted)
  textWork.generation=relay.generation;textWork.status="";textWork.lastMs=0
 end
 if not validPair(p) or translations[pairKey(p)] or (resolveTitle(p) and asciiName(p.character)) then return end
 local k=pairKey(p)
 if textWork.pending[k] or (#textWork.queue>=24) or (not manual and textWork.attempted[k]) then return end
 textWork.pending[k]=true;textWork.queue[#textWork.queue+1]=p
end
local function translationSlots()
 local now=os.clock()
 while textWork.sentAt[1] and now-textWork.sentAt[1]>=60 do table.remove(textWork.sentAt,1) end
 return #textWork.sentAt<6
end
task.spawn(function()
 while alive do
  if textWork.generation~=relay.generation then
   table.clear(textWork.queue);table.clear(textWork.pending);table.clear(textWork.attempted)
   textWork.generation=relay.generation;textWork.status="";textWork.lastMs=0
  end
  if relay.enabled and #textWork.queue>0 and translationSlots() then
   -- Brief coalescing window; a single new match does not wait for every portrait.
   task.wait(.12)
   local generation=relay.generation
   if alive and relay.enabled and textWork.generation==generation then
    local pairsToSend,seen={},{}
    while #pairsToSend<4 and #textWork.queue>0 do
     local p=table.remove(textWork.queue,1);local k=pairKey(p)
     if not translations[k] and not (resolveTitle(p) and asciiName(p.character)) then
      pairsToSend[#pairsToSend+1]=p;seen[k]=true;textWork.attempted[k]=true
     else textWork.pending[k]=nil end
    end
    if #pairsToSend>0 then
     textWork.busy=true;textWork.status="Translating "..#pairsToSend.." name(s)"
     textWork.sentAt[#textWork.sentAt+1]=os.clock()
     local started=os.clock()
     local ok,data,problem=pcall(relayRequest,"/translate","POST",{pairs=pairsToSend})
     if alive and generation==relay.generation then
      textWork.lastMs=(os.clock()-started)*1000
      if ok and data and type(data.translations)=="table" then
       local changed=false
       for _,t in ipairs(data.translations) do
        if validPair(t) and validPair(t.source) and seen[pairKey(t.source)] then
         translations[pairKey(t.source)]=t;learnTitle(t);changed=true
        end
       end
       if changed then persistTranslations() end
       textWork.status=type(data.warning)=="string" and data.warning or "English names updated"
      else textWork.status="Translation unavailable: "..tostring(ok and problem or data):sub(1,110) end
      for k in pairs(seen) do textWork.pending[k]=nil end
     end
     textWork.busy=false
    end
   end
  else task.wait(.4) end
 end
end)
-- Precompute two-character Base64 fragments. Same RGB bytes and dimensions.
local alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local b64pairs={}
for a=0,63 do for b=0,63 do b64pairs[a*64+b]=alphabet:sub(a+1,a+1)..alphabet:sub(b+1,b+1) end end
local function encodeRGB(pixels,W,H,x0,y0,w,h)
 local scaleFactor=math.min(1,384/math.max(w,h))
 local outW=math.max(16,math.floor(w*scaleFactor))
 local outH=math.max(16,math.floor(h*scaleFactor))
 local rows=table.create(outH)
 local offsets=table.create(outW)
 for x=0,outW-1 do offsets[x+1]=math.clamp(math.floor(x0+(x+.5)*w/outW),0,W-1)*4 end
 for y=0,outH-1 do
  local row=table.create(outW)
  local base=math.clamp(math.floor(y0+(y+.5)*h/outH),0,H-1)*W*4
  for x=0,outW-1 do
   local p=base+offsets[x+1]
   local red,green,blue=buffer.readu8(pixels,p),buffer.readu8(pixels,p+1),buffer.readu8(pixels,p+2)
   local alpha=buffer.readu8(pixels,p+3)/255
   if alpha<1 then red=math.floor(red*alpha+255*(1-alpha));green=math.floor(green*alpha+255*(1-alpha));blue=math.floor(blue*alpha+255*(1-alpha)) end
   row[x+1]=b64pairs[red*16+math.floor(green/16)]..b64pairs[(green%16)*256+blue]
  end
  rows[y+1]=table.concat(row)
  if y%32==31 then task.wait() end
 end
 return {width=outW,height=outH,rgb=table.concat(rows)}
end
local function captureReviewImage(f)
 if portraitPayloads[f.key] then return portraitPayloads[f.key] end
 local img
 local ok,payload=pcall(function()
  img=AssetService:CreateEditableImageAsync(Content.fromUri("rbxassetid://"..f.assetId))
  if not img then return nil end
  local sz=img.Size
  local W,H=math.floor(sz.X),math.floor(sz.Y)
  if W<16 or H<16 or W*H>1048576 then return nil end
  local pixels=img:ReadPixelsBuffer(Vector2.zero,sz)
  local x,y,w,h=0,0,W,H
  if f.size.X>0 and f.size.Y>0 then
   x=math.clamp(f.offset.X,0,W-1);y=math.clamp(f.offset.Y,0,H-1)
   w=math.min(f.size.X,W-x);h=math.min(f.size.Y,H-y)
  end
  if w<16 or h<16 then return nil end
  return encodeRGB(pixels,W,H,x,y,w,h)
 end)
 if img then pcall(function()img:Destroy()end) end
 if ok and payload then return payload end
 return nil,ok and "Unsupported image or crop" or tostring(payload):sub(1,150)
end
local function compareVisible(automatic)
 if learningMode.revealActive then return end
 automatic=automatic==true
 if reviewBusy then return end
 if automatic and (not (autoMode.enabled and autoMode.allowed) or os.clock()<autoMode.cooldownUntil) then return end
 if not relay.enabled or not watching then
  jointReview={signature=signature,message="Connect relay and resume watcher first."};return
 end
 if #found<1 then
  identifyNext=not identifyNext
  return
 end
 identifyNext=false
 local snapshot=table.clone(found)
 local group=signature
 local generation=relay.generation
 local function active() return alive and relay.enabled and watching and not learningMode.revealActive and generation==relay.generation end
 local function current() return active() and signature==group end
 reviewBusy=true
 jointReview={signature=group,message="Preparing selected portraits..."}
 task.spawn(function()
  local ok,err=pcall(function()
   local images,keys={},{}
   local recognitionMs=0
   local capacity=automatic and math.min(2,availablePortraitSlots()) or 4
   for _,f in ipairs(snapshot) do
    if not active() or (automatic and not autoMode.enabled) then return end
    if #images>=capacity then break end
    if visibleKey(f.key) and f.assetId and not confirmed[f.key] and not learningMode.lookup(f.key) and not (visualCache[f.key] and visualCache[f.key].trace) and (not automatic or not autoMode.seen[f.key]) then
     local p,problem=captureReviewImage(f)
     if p and visibleKey(f.key) then images[#images+1]=p;keys[#keys+1]=f.key
     elseif not p and visibleKey(f.key) then visualCache[f.key]={state="Pixel capture: "..tostring(problem or "unavailable")} end
    end
   end
   if not active() or (automatic and not autoMode.enabled) then return end
   -- A new clue can appear without invalidating the earlier readable portraits.
   for i=#keys,1,-1 do if not visibleKey(keys[i]) then table.remove(keys,i);table.remove(images,i) end end
   if #images>0 then
    if relay.used+#images>relay.limit then autoMode.enabled=false;autoMode.stopReason="Session recognition limit reached.";jointReview={signature=group,message=autoMode.stopReason};return end
    relay.used+=#images
    for _,k in ipairs(keys) do
     autoMode.sentAt[#autoMode.sentAt+1]=os.clock()
     if automatic then autoMode.seen[k]=true end
    end
    jointReview={signature=group,message="AnimeTrace identifying "..#images.." portraits..."}
    local data,problem=relayRequest("/recognize","POST",{images=images,automatic=automatic})
    if not alive or generation~=relay.generation then return end
    if not data or type(data.results)~="table" then
     local reason=tostring(problem or "invalid reply")
     if automatic then autoMode.failure(reason) end
     relay.state="Recognition: "..reason
     if active() then jointReview={signature=signature,message=relay.state} end
     return
    end
    recognitionMs=tonumber(data.ms) or 0
    for i,k in ipairs(keys) do
     local v=data.results[i]
     if type(v)=="table" and type(v.candidates)=="table" then
      local list={}
      for _,p in ipairs(v.candidates) do if validPair(p) and #list<3 then list[#list+1]={anime=p.anime,character=p.character} end end
      visualCache[k]={trace=true,raw=list,uncertain=v.uncertain~=false,state=#list>0 and "AnimeTrace match" or "No character detected",timing=tonumber(v.ms)}
      if #list>0 then recent[k]={raw=list,uncertain=v.uncertain~=false,at=os.time()} end
      materialize(visualCache[k])
      if list[1] then enqueueTranslation(list[1],not automatic) end
     else
      local stageName=type(v)=="table" and tostring(v.stage or "Recognition") or "Recognition"
      local problem=type(v)=="table" and tostring(v.error or "No result") or "No result"
      visualCache[k]={state=stageName..": "..problem,timing=type(v)=="table" and tonumber(v.ms) or nil}
      if automatic then autoMode.failure(problem,stageName);relay.state=visualCache[k].state end
     end
    end
   end
   if #images>0 then persistRecent() end
   if not active() then return end
   -- Previously recognized images can request missing English names with F6.
   if not automatic then
    for _,f in ipairs(snapshot) do
     local v=visualCache[f.key]
     if not confirmed[f.key] and not learningMode.lookup(f.key) and v and v.trace and v.raw[1] then enqueueTranslation(v.raw[1],true) end
    end
   end
   if not current() then return end
   local matched,english,failed=0,0,0
   local firstError=nil
   for _,f in ipairs(snapshot) do
    local v=visualCache[f.key]
    if confirmed[f.key] or learningMode.lookup(f.key) then matched+=1;english+=1
    elseif v and v.matches and v.matches[1] then
     matched+=1;if v.matches[1].titleEnglish then english+=1 end
    else failed+=1;firstError=firstError or (v and v.state or "No readable result") end
   end
   local timings=("Trace %.1fs | Last translation %.1fs"):format(recognitionMs/1000,textWork.lastMs/1000)
   local message
   if matched==0 then message="No matches: "..tostring(firstError or "Unknown")
   else
    message=("Matched %d/%d | English titles %d/%d"):format(matched,#snapshot,english,matched)
    if failed>0 then message=message.." | "..tostring(firstError) end
   end
   jointReview={signature=group,completed=true,message=message.."\n"..timings}
  end)
  if not ok then
   if automatic and alive and generation==relay.generation then autoMode.failure("Review failed: "..tostring(err):sub(1,100)) end
   relay.state="Review failed: "..tostring(err):sub(1,100)
   if active() then jointReview={signature=signature,message=relay.state} end
  end
  reviewBusy=false
 end)
end
local result=text(auto,"Waiting for a visible practice question...",0,75,446,54,17,C.white)
text(auto,"LOCAL + ANIMETRACE",0,0,155,20,11,C.muted)
autoMode.button=button(auto,"Auto: OFF",162,0,134,24,function()
 if not relay.enabled or not watching then
  jointReview={signature=signature,message="Connect AnimeTrace and resume watcher first."};return
 end
 if not autoMode.allowed then
  jointReview={signature=signature,message="Deploy the V14.4 Worker to enable auto mode."};return
 end
 if not autoMode.enabled and relay.used>=relay.limit then
  jointReview={signature=signature,message="Session recognition limit reached."};return
 end
 autoMode.enabled=not autoMode.enabled
 if autoMode.enabled then autoMode.stopReason="" end
 identifyNext=false
end)
shortcuts.identifyButton=button(auto,"Identify / F6",302,0,144,24,function()compareVisible(false)end)
local monitorBtn
local panels={}
for i=1,4 do
 local x=(i-1)*113
 local slot=new("Frame",auto,{Position=UDim2.fromOffset(x,134),Size=UDim2.fromOffset(107,162),BackgroundColor3=C.panel,BorderSizePixel=0})
 stroke(slot)
 local pic=new("ImageLabel",slot,{Position=UDim2.fromOffset(3,3),Size=UDim2.fromOffset(101,94),BackgroundTransparency=1,Image="",ScaleType=Enum.ScaleType.Fit})
 local caption=text(slot,"Clue "..i.."\nWaiting",4,99,99,60,11,C.muted)
 caption.TextXAlignment=Enum.TextXAlignment.Center
 caption.TextYAlignment=Enum.TextYAlignment.Top
 panels[i]={pic=pic,caption=caption,slot=slot}
 local index=i
 local selectCard=new("TextButton",slot,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="",ZIndex=5})
 bind(selectCard.Activated,function()
  local f=found[index];if not f then return end
  asset.Text=f.key
  local known=confirmed[f.key] or learningMode.lookup(f.key)
  answer.Text=known and known.anime or ""
  charField.Text=known and known.character or ""
  local v=visualCache[f.key]
  local detail=""
  if v and v.matches then
   for j,m in ipairs(v.matches) do
    detail=detail.."\n"..j..". "..m.character.." / "..m.anime..(m.translated and "" or " (original; translation pending)").."\nOriginal: "..m.originalCharacter.." / "..m.originalAnime
   end
  elseif v then detail="\n"..tostring(v.state)..(v.timing and ("\nRecognition: "..string.format("%.1fs",v.timing/1000)) or "") end
  refreshLibrary("Selected image "..index..". Enter only a verified answer."..detail)
  show("Clues")
 end)
end
local extra=text(auto,"Waiting for visible clue cards.",0,303,446,43,11,C.muted)
local green=Color3.fromRGB(115,220,155)
local amber=Color3.fromRGB(245,201,110)
local function candidates(f)
 local verified=confirmed[f.key]
 if verified then return {{anime=verified.anime,character=verified.character~="" and verified.character or nil,score=100,source="Confirmed reference",verified=true}} end
 local learned=learningMode.lookup(f.key)
 if learned then return {{anime=learned.anime,score=70,source="Local database",titleEnglish=true,learned=true}} end
 local v=visualCache[f.key]
 if v and v.trace then materialize(v) end
 return v and v.matches or {}
end
local function progressText(f)
 local v=visualCache[f.key]
 return v and v.state or "Click Identify cards"
end
local function update()
 shortcuts.candidate=nil
 local votes={}
 local matched,english,localHits,traceHits=0,0,0,0
 for i=1,4 do
  local panel=panels[i];local f=found[i]
  panel.caption.TextColor3=C.muted
  if not f then
   panel.pic.Image="";panel.caption.Text="Clue "..i.."\nWaiting"
  else
   panel.pic.Image=f.image;panel.pic.ImageRectOffset=f.offset;panel.pic.ImageRectSize=f.size
   local list=candidates(f);local e=f.assetId and cache[f.assetId];local top=list[1]
   if top then
    matched+=1
    if top.learned or top.verified then localHits+=1 elseif top.source=="AnimeTrace" then traceHits+=1 end
    if top.titleEnglish or top.verified then english+=1 end
    local tied=list[2] and top.score==list[2].score
    panel.caption.Text=(top.character or top.anime).."\n"..(tied and "Ambiguous" or (top.character and top.anime or top.source))..(top.certainty and ("\n"..(top.provider or "AI")..": "..top.certainty..(top.timing and (" "..top.timing:match("^[^ ]+")) or "")) or "")
    panel.caption.TextColor3=(top.verified and not tied) and green or amber
    -- Multiple plausible candidates can corroborate each other across cards.
    local counted={}
    for _,m in ipairs(list) do
     local k=m.titleEnglish or m.verified
      k=k and norm(m.anime) or m.anime
     if k~="" and not counted[k] and m.score>=math.max(5,top.score-3) then
      counted[k]=true
      local v=votes[k] or {anime=m.anime,score=0,clues=0,confirmed=0,pairs=0,learned=0}
      v.score+=m.score;v.clues+=1
      if m.verified then v.confirmed+=1 end
      if m.learned then v.learned+=1 end
      if m.source=="AnimeTrace" and m.certainty~="low" and m.titleEnglish then v.pairs+=1 end
      votes[k]=v
     end
    end
   elseif f.assetId then
    panel.caption.Text="Unidentified\n"..progressText(f):sub(1,100)
   else panel.caption.Text="Unknown image ID" end
  end
 end
 local ranked={}
 for _,v in pairs(votes) do ranked[#ranked+1]=v end
 table.sort(ranked,function(x,y) if x.confirmed~=y.confirmed then return x.confirmed>y.confirmed end;if x.clues~=y.clues then return x.clues>y.clues end;if x.pairs~=y.pairs then return x.pairs>y.pairs end;if x.score~=y.score then return x.score>y.score end;return x.anime<y.anime end)
 if #found==0 then
  result.Text=watching and "Waiting for a visible practice question..." or "Watcher paused."
  result.TextColor3=C.white
  extra.Text=identifyNext and "Next query armed: waiting for visible portraits." or "Identify cards queries now, or arms the next visible question."
 elseif ranked[1] then
  local first,second=ranked[1],ranked[2]
  local conflict=second and first.confirmed==second.confirmed and first.clues==second.clues
  local supported=not conflict and (first.confirmed>0 or (first.clues>=2 and (first.pairs>=1 or first.learned>=2)))
  if not conflict then shortcuts.candidate={title=first.anime,signature=signature} end
  result.TextColor3=supported and green or amber
  result.Text=(supported and "Supported: " or "Unverified: ")..first.anime..(conflict and (" / "..second.anime) or "")
  local alts={};for i=2,math.min(3,#ranked) do alts[#alts+1]=ranked[i].anime end
  extra.Text=("Local: %d | AnimeTrace: %d | Unknown: %d"):format(localHits,traceHits,#found-matched)..("\nSupport %d/%d | Database %d"):format(first.clues,#found,learningMode.count)..(#alts>0 and (" | Other: "..table.concat(alts," / ")) or "")
 else
  result.TextColor3=amber
  result.Text="Unknown anime | "..#found.." visible clue(s)"
  extra.Text=("Local: 0 | AnimeTrace: 0 | Unknown: %d\n"):format(#found)..relay.state
 end
 if jointReview and jointReview.signature==signature and #found>=1 then
  if jointReview.completed then
   extra.Text=("Local: %d | AnimeTrace: %d | Unknown: %d"):format(localHits,traceHits,#found-matched)
   if textWork.busy then extra.Text=extra.Text.." | Translating names"
   elseif #textWork.queue>0 then extra.Text=extra.Text.." | Names queued"
   elseif textWork.status~="" then extra.Text=extra.Text.." | "..textWork.status:sub(1,70) end
   extra.Text=extra.Text..("\nLast translation %.1fs"):format(textWork.lastMs/1000)
   if matched==0 then extra.Text=extra.Text.."\n"..tostring(jointReview.message):sub(1,100) end
  else extra.Text=tostring(jointReview.message):sub(1,160) end
 end
end
monitorBtn=button(auto,"Pause watcher",0,30,216,32,function()
 watching=not watching;monitorBtn.Text=watching and "Pause watcher" or "Resume watcher"
 if not watching then identifyNext=false;found={};activeAssets={};signature="";update();status.Text="AUTO | watcher paused";learningMode.replay.armed=false;learningMode.replay.state="Replay cancelled: watcher paused";if learningMode.enabled then learningMode.diagnostic("Watcher paused",false) end;learningMode.render() end
end)
learningMode.autoToggle=button(auto,"Learning: ON",230,30,216,32,function() learningMode.toggleAction() end)
-- Experimental read-only observer. Never submits answers, clicks reward buttons, or queries a provider.
-- Observations stay separate from the manually confirmed reference cache.
function storage.learned(d,raw)
 if #raw>8000000 or d.version~=1 or type(d.entries)~="table" then return false end
 local n=0
 for k,e in pairs(d.entries) do
  n+=1
  if n>20000 or not validKey(k) or type(e)~="table" or type(e.anime)~="string" or #e.anime<1 or #e.anime>200 then return false end
 end
 return true
end
function learningMode.load()
 if type(readfile)~="function" or type(writefile)~="function" then learningMode.canWrite=false;learningMode.storage="Session only: local file I/O unavailable";return end
 local raw,source=storage.load(learningMode.file,storage.learned)
 if not raw then
  if source~="missing" then learningMode.canWrite=false;learningMode.storage="Existing database unreadable; not overwritten";return end
  learningMode.storage="New local database";return
 end
 if type(raw)~="string" or #raw>8000000 then learningMode.canWrite=false;learningMode.storage="Database too large or unreadable; not overwritten";return end
 local parsed,data=pcall(function()return Http:JSONDecode(raw)end)
 if not parsed or type(data)~="table" or data.version~=1 or type(data.entries)~="table" then learningMode.canWrite=false;learningMode.storage="Invalid database; not overwritten";return end
 for k,e in pairs(data.entries) do
  if not validKey(k) or type(e)~="table" or type(e.anime)~="string" or #e.anime<1 or #e.anime>200 or learningMode.count>=20000 then
   learningMode.entries={};learningMode.count=0;learningMode.canWrite=false;learningMode.storage="Invalid entry or capacity exceeded; original file preserved";return
  end
  local alternatives={}
  if type(e.alternatives)=="table" then
   for _,a in ipairs(e.alternatives) do
    if type(a)=="string" and #a>0 and #a<=200 and #alternatives<20 then alternatives[#alternatives+1]=a end
   end
  end
  local tiers={}
   if type(e.tiers)=="table" then for t in pairs(learningMode.tierTargets) do if e.tiers[t]==true then tiers[t]=true end end end
   learningMode.entries[k]={anime=e.anime,alternatives=alternatives,tiers=tiers}
  learningMode.count+=1
 end
 learningMode.rounds=math.max(0,math.floor(tonumber(data.rounds) or 0))
 learningMode.storage=source=="backup" and "Recovered local backup" or "Loaded locally"
 learningMode.dry=math.max(0,math.floor(tonumber(data.dry) or 0))
end
function learningMode.save()
 if not learningMode.canWrite then return end
 local ok=pcall(function()
  local raw=Http:JSONEncode({version=1,rounds=learningMode.rounds,dry=learningMode.dry,entries=learningMode.entries})
  assert(#raw<=8000000,"Database exceeds safe size")
  storage.write(learningMode.file,raw,storage.learned)
 end)
 learningMode.storage=ok and "Saved locally" or "Save failed; check local files before continuing"
 return ok
end
function learningMode.render()
 if not learningMode.info then return end
 local titles,conflicts={},0
 local byTier={easy={},medium={},hard={},otaku={}}
 local tierUnknown=0
 for _,e in pairs(learningMode.entries) do
  titles[norm(e.anime)]=true
  if #e.alternatives>0 then conflicts+=1
  else
   local classified=false
   for t in pairs(learningMode.tierTargets) do
    if e.tiers and e.tiers[t] then byTier[t][norm(e.anime)]=true;classified=true end
   end
   if not classified then tierUnknown+=1 end
  end
 end
 local titleCount=0;for _ in pairs(titles) do titleCount+=1 end
 local counts={}
 for _,t in ipairs({"easy","medium","hard","otaku"}) do
  local n=0;for _ in pairs(byTier[t]) do n+=1 end
  counts[#counts+1]=t:gsub("^%l",string.upper)..": "..n.."/"..learningMode.tierTargets[t]
 end
 local coverage=table.concat(counts," | ")
 if learningMode.toggle then learningMode.toggle.Text=learningMode.enabled and "Learning: ON" or "Learning: OFF" end
 if learningMode.autoToggle then learningMode.autoToggle.Text=learningMode.enabled and "Learning: ON" or "Learning: OFF" end
 if learningMode.replayButton then learningMode.replayButton.Text=learningMode.replay.armed and "Cancel replay test" or "Arm one replay" end
 if learningMode.replayLabel then learningMode.replayLabel.Text=learningMode.replay.state end
 local idx,total,goal={},0,0
 for _,t in ipairs({"easy","medium","hard","otaku"}) do
  local n=learningMode.index.counts[t];local target=learningMode.tierTargets[t]
  total+=n;goal+=target
  idx[#idx+1]=t:gsub("^%l",string.upper)..": "..n.."/"..target
 end
 learningMode.info.Text=("Game Index: %d/%d series (%.1f%%)\n%s\n%s\nOpen the game Index to refresh.\n\n"):format(total,goal,100*total/goal,table.concat(idx," | "),learningMode.index.source)..("Saved portrait IDs: %d | Series observed: %d\nQuestions observed: %d | New this session: %d\nConflicting IDs: %d | No-new streak: %d\n%s\n\n%s"):format(learningMode.count,titleCount,learningMode.rounds,learningMode.sessionNew,conflicts,learningMode.dry,learningMode.storage,learningMode.notice).."\n\nLearned database series (tier-tagged): "..coverage.."\nUnclassified legacy portrait IDs: "..tierUnknown
end
function learningMode.diagnostic(message,remember)
 if remember then learningMode.lastDiagnostic=message end
 if learningMode.diagLabel then
  learningMode.diagLabel.Text="Current: "..message.."\nLast reveal check: "..(learningMode.lastDiagnostic or "none yet")
 end
end
function learningMode.observe(all,v,answer,isCharacters,difficulty)
 -- Only the completed-question layout shown in the supplied Easy/Characters example:
 -- The answer input can remain mounted underneath the reveal; it is not a phase indicator.
 -- Require the completed-question marker and exclude the final results screen.
 local cards,labels={},{}
 local missed,finalResults=false,false
 for _,o in ipairs(all) do
  if o:IsA("TextLabel") or o:IsA("TextButton") then
   local x1,y1,x2,y2=visibleRect(o)
   if x1 then
    local s=trim(tostring(o.Text or ""));local w=words(s)
    if w=="missed" or w=="correct" then missed=true end
    if w=="final results" then finalResults=true end
    local cx,cy=(x1+x2)/2,(y1+y2)/2
    if #s>=2 and #s<=200 and norm(s)~="" and cx>=v.X*.38 and cx<=v.X*.62 and cy>=v.Y*.53 and cy<=v.Y*.84 and x2-x1>=v.X*.10 and y2-y1>=v.Y*.025 and not ({["missed"]=true,["correct"]=true,["characters"]=true,["final results"]=true,["play again"]=true,["type the anime"]=true,["points"]=true,["skip"]=true,["players"]=true,["powers"]=true,["left"]=true,["easy"]=true,["medium"]=true,["hard"]=true,["otaku"]=true})[w] and not s:match("^%d+$") then
     local canonical=exactTitle(s)
     local score=(canonical and 3 or 0)+math.min(1,(x2-x1)/v.X)+math.min(1,(y2-y1)/v.Y)
     labels[#labels+1]={title=s,score=score,normalized=norm(s)}
    end
   end
  elseif (o:IsA("ImageLabel") or o:IsA("ImageButton")) and o.ImageTransparency<.95 then
   local x1,y1,x2,y2=visibleRect(o)
   if x1 then
    local w,h=x2-x1,y2-y1;local x,y=(x1+x2)/2,(y1+y2)/2
    if y>=v.Y*.15 and y<=v.Y*.55 and w>=v.X*.10 and w<=v.X*.30 and h>=v.Y*.25 and h<=v.Y*.72 and w/h>=.35 and w/h<=1.2 then
     local k=imageKey(o)
     if validKey(k) then cards[#cards+1]={key=k,x=x,area=w*h} end
    end
   end
  end
 end
 if finalResults then
  learningMode.candidate="";learningMode.lastCommit=""
  learningMode.diagnostic("Final results: no question collected",false)
  return
 end
 if not missed or not isCharacters then
  learningMode.candidate="";learningMode.lastCommit=""
  learningMode.diagnostic(("Waiting for completed Characters question | Reveal marker: %s | Characters: %s | cards: %d | text: %d"):format(missed and "yes" or "no",isCharacters and "yes" or "no",#cards,#labels),missed)
  return
 end
 table.sort(cards,function(a,b)return a.area>b.area end)
 local selected={}
 for _,c in ipairs(cards) do
  local overlap=false
  for _,p in ipairs(selected) do if p.key==c.key or math.abs(p.x-c.x)<v.X*.085 then overlap=true;break end end
  if not overlap then selected[#selected+1]=c end
 end
 if #selected~=4 then learningMode.candidate="";learningMode.notice="Reveal seen; waiting for exactly four distinct readable portrait IDs.";learningMode.diagnostic(("Reveal: %d distinct cards; expected 4 | %d text candidates"):format(#selected,#labels),true);learningMode.render();return end
 table.sort(selected,function(a,b)return a.x<b.x end)
 if selected[1].x>v.X*.32 or selected[4].x<v.X*.68 then learningMode.candidate="";learningMode.diagnostic("Reveal: card positions outside expected layout",true);return end
 for i=2,4 do if selected[i].x-selected[i-1].x<v.X*.12 then learningMode.candidate="";learningMode.diagnostic("Reveal: card positions too close together",true);return end end
 table.sort(labels,function(a,b)return a.score>b.score end)
 local best=labels[1]
 if not best then learningMode.candidate="";learningMode.notice="Four cards found, but no readable revealed title.";learningMode.diagnostic("Reveal: 4 cards; no title candidates",true);learningMode.render();return end
 -- Ambiguous unrelated title-like labels are rejected instead of being guessed.
 for i=2,#labels do
  if labels[i].normalized~=best.normalized and (best.score<3 or best.score-labels[i].score<.2) then
   learningMode.candidate="";learningMode.notice="Ambiguous reveal text; observation skipped.";learningMode.diagnostic("Reveal: multiple possible title labels",true);learningMode.render();return
  end
 end
 local keys={};for _,c in ipairs(selected) do keys[#keys+1]=c.key end
 local sig=table.concat(keys,"|").."|"..best.normalized
 local now=os.clock()
 if sig~=learningMode.candidate then learningMode.candidate=sig;learningMode.stableAt=now;learningMode.diagnostic("Reveal: 4 cards and title; awaiting stable observation",true);return end
 if now-learningMode.stableAt<.35 or (sig==learningMode.lastCommit and now-learningMode.lastCommitAt<120) then return end
 learningMode.lastCommit=sig;learningMode.lastCommitAt=now
 local added,conflicted=0,0
 for _,k in ipairs(keys) do
  local e=learningMode.entries[k]
  if not e and learningMode.count<20000 then
   learningMode.entries[k]={anime=best.title,alternatives={},tiers={}}
   learningMode.count+=1;added+=1
  elseif e and norm(e.anime)~=best.normalized then
   local exists=false;for _,a in ipairs(e.alternatives) do if norm(a)==best.normalized then exists=true;break end end
   if not exists and #e.alternatives<20 then e.alternatives[#e.alternatives+1]=best.title;conflicted+=1 end
  end
  e=learningMode.entries[k]
  if e and difficulty and norm(e.anime)==best.normalized then
   e.tiers=e.tiers or {};e.tiers[difficulty]=true
  end
 end
 learningMode.rounds+=1;learningMode.sessionRounds+=1;learningMode.sessionNew+=added
 learningMode.dry=added==0 and learningMode.dry+1 or 0
 learningMode.notice=("Observed: %s | +%d new | %d new conflicts\nContinuous learning; reveal verified."):format(best.title,added,conflicted)
 if learningMode.count>=20000 then learningMode.enabled=false;learningMode.notice=learningMode.notice.."\nCapacity reached; learning paused." end
 learningMode.save();learningMode.render();learningMode.diagnostic(("Accepted reveal: %d new portrait IDs"):format(added),true)
end
learningMode.load()
learningMode.indexLoad()
if not learningMode.canWrite then learningMode.enabled=false end
function learningMode.toggleAction()
 learningMode.enabled=not learningMode.enabled
 learningMode.candidate="";learningMode.lastCommit=""
 if learningMode.enabled then
  watching=true;monitorBtn.Text="Pause watcher"
  learningMode.notice="Collecting confirmed post-question reveals while recognition runs."
  learningMode.diagnostic("Watcher running; awaiting completed question",false)
 else
  learningMode.notice="Learning paused; recognition unchanged."
  learningMode.replay.armed=false
  learningMode.replay.state="Replay test cancelled: learning paused"
 end
 learningMode.render()
end
function learningMode.replayAction()
 local q=learningMode.replay
 if q.armed then q.armed=false;q.state="Replay test cancelled"
 elseif not learningMode.privateSolo() then q.state="Blocked: private solo server cannot be verified"
 elseif not learningMode.enabled or not learningMode.canWrite or not watching then q.state="Enable learning and local saving first"
 else q.armed=true;q.attempted=false;q.readyAt=nil;q.state="Armed for one replay; waiting for Final Results" end
 learningMode.render()
end
function learningMode.checkReplay(all,finalResults)
 local q=learningMode.replay
 if not q.armed then return end
 if not learningMode.privateSolo() or not learningMode.enabled or not learningMode.canWrite then
  q.armed=false;q.state="Stopped: private solo or saving condition lost";learningMode.render();return
 end
 if not finalResults then q.readyAt=nil;return end
 local target=nil
 for _,o in ipairs(all) do
  if (o:IsA("TextLabel") or o:IsA("TextButton")) and words(o.Text)=="play again" and visibleRect(o) then
   local b=o
   while b and b~=parent and not b:IsA("GuiButton") do b=b.Parent end
   if b and b:IsA("GuiButton") and b.Active and visibleRect(b) then
    if target and target~=b then q.armed=false;q.state="Stopped: ambiguous replay buttons";learningMode.render();return end
    target=b
   end
  end
 end
 if not target then q.readyAt=nil;return end
 if not q.readyAt then q.readyAt=os.clock();q.state="Play Again detected; preparing one replay";learningMode.render();return end
 if os.clock()-q.readyAt<1 then return end
 q.armed=false;q.attempted=true
 learningMode.save()
 if learningMode.storage~="Saved locally" then q.state="Stopped: database save failed";learningMode.render();return end
 -- One direct UI activation only, with no retries, no remotes, and no AFK bypass.
 local ok,err=pcall(function()
  assert(learningMode.privateSolo() and visibleRect(target),"Private server or replay button unavailable")
  local x1,y1,x2,y2=visibleRect(target)
  local x,y=math.floor((x1+x2)/2),math.floor((y1+y2)/2)
  local hits=parent:GetGuiObjectsAtPosition(x,y)
  assert(hits[1] and (hits[1]==target or hits[1]:IsDescendantOf(target)),"Replay button is covered; minimize AnimeHub")
  local input=game:GetService("VirtualInputManager")
  input:SendMouseButtonEvent(x,y,0,true,game,0)
  input:SendMouseButtonEvent(x,y,0,false,game,0)
 end)
 q.state=ok and "One replay click sent; verify next round manually" or ("Replay blocked: "..tostring(err):sub(1,90))
 learningMode.render()
end
text(pages.Learning,"Continuous learning works with recognition. Only revealed answers are saved.",0,0,446,52,12,C.muted)
learningMode.toggle=button(pages.Learning,"Learning: ON",0,54,216,30,learningMode.toggleAction)
button(pages.Learning,"Save all now",230,54,216,30,function() if storage.checkpoint then storage.checkpoint() else learningMode.save();learningMode.render() end end)
learningMode.info=results(pages.Learning,90,150)
learningMode.diagLabel=text(pages.Learning,"Current: Awaiting reveal",0,242,446,42,11,C.muted)
learningMode.replayButton=button(pages.Learning,"Arm one replay",0,286,216,28,learningMode.replayAction)
button(pages.Learning,"Clear current matches",230,286,216,28,function()
 if reviewBusy then return end
 for _,f in ipairs(found) do visualCache[f.key]=nil;recent[f.key]=nil end
 persistRecent();jointReview=nil
end)
learningMode.replayLabel=text(pages.Learning,learningMode.replay.state,0,316,446,32,11,C.muted)
learningMode.render()

local function scan()
 learningMode.perf.lastScan=os.clock()
 local v=viewport()
 local all=learningMode.perfObjects()
 local perf=learningMode.perf
 local answer=nil
 local isCharacters=false
 local finalResults,completed,difficulty=false,false,nil
 local tierCount=0
 -- The screenshots show the answer field just below the four clue cards.
 -- Use the actual visible answer field if possible, not mouse calibration.
 for _,o in ipairs(all) do
  if o:IsA("TextBox") then
   local ph=words(o.PlaceholderText)
   if ph:find("type the anime",1,true) and visibleRect(o) then answer=o end
  elseif (o:IsA("TextLabel") or o:IsA("TextButton")) and o.TextTransparency<.95 then
   local raw=tostring(o.Text or "")
   if #raw<=40 then
    local w=words(raw)
    if w=="characters" or w=="final results" or w=="missed" or w=="correct" or learningMode.tierTargets[w] then
     local x1,y1,x2,y2=visibleRect(o)
     if x1 then
      if w=="characters" then isCharacters=true end
      if w=="final results" then finalResults=true end
      if w=="missed" or w=="correct" then completed=true end
      if learningMode.tierTargets[w] and (x1+x2)/2>=v.X*.75 and (y1+y2)/2<=v.Y*.22 then
       if difficulty~=w then tierCount+=1;difficulty=w end
      end
     end
    end
   end
  end
 end
 if tierCount~=1 then difficulty=nil end
 perf.active=(answer~=nil) or completed or finalResults or (isCharacters and difficulty~=nil)
 learningMode.revealActive=completed or finalResults
 if not perf.active and os.clock()>=perf.indexAt then
  perf.indexAt=os.clock()+1.5
  learningMode.indexObserve(all)
 elseif perf.active then
  learningMode.index.candidate=""
 end
 if learningMode.enabled then
  if completed and isCharacters and not finalResults then
   learningMode.observe(all,v,answer,isCharacters,difficulty)
  else
   learningMode.candidate="";learningMode.lastCommit=""
   learningMode.diagnostic(finalResults and "Final results: no question collected" or "Waiting for completed Characters question",false)
  end
 end
 if learningMode.replay.armed then learningMode.checkReplay(all,finalResults) end
 if learningMode.revealActive then
  local wasActive=#found>0 or signature~="" or not perf.cleared
  found={};activeAssets={};signature="";identifyNext=false
  if wasActive then update();perf.cleared=true end
  status.Text=(finalResults and "FINAL RESULTS" or "REVEAL").." | "..learningMode.count.." saved portraits | "..learningMode.replay.state
  return
 end
 if not perf.active then
  if #found>0 or signature~="" or not perf.cleared then
   found={};activeAssets={};signature="";update();perf.cleared=true
  end
  status.Text="IDLE | low-power watcher | "..learningMode.count.." saved portraits"
  return
 end
 perf.cleared=false
 local nextFound={}
 if answer then
  local ax,ay,ar=visibleRect(answer)
  local left=math.max(0,ax-v.X*.035)
  local right=math.min(v.X,ar+v.X*.15)
  local top=math.max(0,ay-v.Y*.60)
  local bottom=ay
  -- Only large portrait-shaped cards above the visible answer box.
  for _,o in ipairs(all) do
   if (o:IsA("ImageLabel") or o:IsA("ImageButton")) and o.ImageTransparency<.95 then
    local x1,y1,x2,y2=visibleRect(o)
    if x1 then
     local w,h=x2-x1,y2-y1;local x,y=(x1+x2)/2,(y1+y2)/2
     if x>=left and x<=right and y>=top and y<=bottom and w>=v.X*.065 and w<=v.X*.27 and h>=v.Y*.18 and h<=v.Y*.67 and w/h>=.35 and w/h<=1.1 then
      local k,n=imageKey(o)
      if k then nextFound[#nextFound+1]={key=k,assetId=n,image=o.Image,offset=o.ImageRectOffset,size=o.ImageRectSize,x=x,y=y,area=w*h,aspect=w/h} end
     end
    end
   end
  end
 end
 -- Group overlapping images into one candidate per clue slot. Largest portrait first.
 table.sort(nextFound,function(a,b) if a.area~=b.area then return a.area>b.area end;return a.key<b.key end)
 local unique,seen={},{}
 for _,f in ipairs(nextFound) do
  local overlap=false
  for _,g in ipairs(unique) do if math.abs(f.x-g.x)<v.X*.065 and math.abs(f.y-g.y)<v.Y*.11 then overlap=true;break end end
  if not seen[f.key] and not overlap and #unique<4 then
   seen[f.key]=true;unique[#unique+1]=f
  end
 end
 table.sort(unique,function(a,b) if a.x~=b.x then return a.x<b.x end;return a.key<b.key end)
 local keys={};activeAssets={}
 for _,f in ipairs(unique) do keys[#keys+1]=f.key;if f.assetId then activeAssets[f.assetId]=true end end
 for k in pairs(portraitPayloads) do if not seen[k] then portraitPayloads[k]=nil end end
 local sig=table.concat(keys,"|")
 if sig~=signature then
  signature=sig;autoMode.stableAt=os.clock()
  -- Discard queued lookups from the previous question, but keep completed cache entries.
  local keep={};for _,n in ipairs(queue) do if activeAssets[n] then keep[#keep+1]=n else queued[n]=nil end end;queue=keep
 end
 -- Respect the personal lookup rate limit; only query distinct visible uncached portraits.
 found=unique
 if autoMode.enabled and relay.enabled then
  for _,f in ipairs(found) do
   local v=visualCache[f.key]
   if not confirmed[f.key] and not learningMode.lookup(f.key) and v and v.trace and v.raw[1] then enqueueTranslation(v.raw[1],false) end
  end
 end
 if identifyNext and #found>0 and relay.enabled and not reviewBusy then identifyNext=false;compareVisible(false) end
 if autoMode.allowed and autoMode.enabled and relay.enabled and not reviewBusy and os.clock()>=autoMode.cooldownUntil and os.clock()-autoMode.stableAt>=0.4 then
  if availablePortraitSlots()>0 then
   for _,f in ipairs(found) do
    if f.assetId and not confirmed[f.key] and not learningMode.lookup(f.key) and not visualCache[f.key] and not autoMode.seen[f.key] then compareVisible(true);break end
   end
  end
 end
 autoMode.button.Text=not autoMode.allowed and "Auto: OFF" or (autoMode.enabled and (os.clock()<autoMode.cooldownUntil and "Auto: waiting" or "Auto: ON") or "Auto: OFF")
 update()
 if autoMode.stopReason~="" and not autoMode.enabled then status.Text="AUTO stopped | "..autoMode.stopReason:sub(1,92)
 elseif autoMode.enabled and os.clock()<autoMode.cooldownUntil then status.Text=("AUTO | cooldown %ds"):format(math.ceil(autoMode.cooldownUntil-os.clock())).." | "..autoMode.lastError:sub(1,70)
 elseif not answer then status.Text="AUTO | waiting for the anime answer box"
 elseif #found==0 then status.Text="AUTO | answer box detected; waiting for clue cards"
 elseif autoMode.enabled and reviewBusy then status.Text="AUTO | AnimeTrace recognition in progress"
 elseif textWork.busy then status.Text="ENGLISH | "..textWork.status
 elseif #textWork.queue>0 then status.Text=translationSlots() and ("ENGLISH | queued names: "..#textWork.queue) or "ENGLISH | waiting for translation rate limit"
 elseif autoMode.enabled and availablePortraitSlots()==0 then status.Text="AUTO | waiting for request rate limit"
 else status.Text=("AUTO | %d clue(s) | %s"):format(#found,isCharacters and "Characters" or "visible cards") end
end
task.spawn(function()
 while alive do
  if watching then
   local ok,err=pcall(scan)
   if ok then learningMode.perf.lastSuccess=os.clock();learningMode.perf.lastError=nil end
   if not ok then learningMode.perf.lastError=tostring(err);learningMode.perf.dirty=true;status.Text="Watcher: "..tostring(err):sub(1,105);if learningMode.enabled then learningMode.diagnostic("Watcher error: "..tostring(err):sub(1,100),true) end end
  end
  task.wait(watching and learningMode.perf.active and .40 or .75)
 end
end)
local pr=pages.Practice
local pool={}
for _,a in ipairs(db) do if #a.characters>0 then pool[#pool+1]=a end end
local current=nil;local shown=1;local rounds=0;local wins=0
local clue=text(pr,"",0,0,446,96,16)
local guess=field(pr,"Type the anime title here",0,105,446,35)
local feedback=text(pr,"",0,191,446,143,14,C.muted)
local function nextQuestion()
 current=pool[math.random(1,#pool)];shown=1
 local names=table.clone(current.characters)
 for i=#names,2,-1 do local j=math.random(i);names[i],names[j]=names[j],names[i] end
 current={title=current.title,aliases=current.aliases,characters=names}
 clue.Text="Character 1: "..names[1];guess.Text="";feedback.Text="Score: "..wins.."/"..rounds
end
local resolved=false
local function advance() resolved=false;nextQuestion() end
button(pr,"Check answer",0,150,141,32,function()
 if resolved then return end
 local n=norm(guess.Text);if n=="" then return end
 local ok=n==norm(current.title)
 for _,v in ipairs(current.aliases) do if n==norm(v) then ok=true end end
 rounds+=1;resolved=true;if ok then wins+=1 end
 feedback.Text=(ok and "Correct!" or "Answer: "..current.title).."\nScore: "..wins.."/"..rounds
end)
button(pr,"Next clue",150,150,142,32,function()
 if resolved then return end
 shown=math.min(shown+1,#current.characters,4)
 local lines={};for i=1,shown do lines[#lines+1]="Character "..i..": "..current.characters[i] end;clue.Text=table.concat(lines,"\n")
end)
button(pr,"New question",301,150,145,32,advance)
local settings=pages.Settings
local characterCount=0;local castCount=0
for _,a in ipairs(db) do characterCount+=#a.characters;if #a.characters>0 then castCount+=1 end end
local catalogLabel=text(settings,#db.." bundled titles | "..characterCount.." character names\n"..catalogState.."\nNot the verified Roblox question list.",0,0,446,48,12)
task.spawn(function() while alive do catalogLabel.Text=#db.." bundled titles | "..characterCount.." character-name entries\n"..catalogState.."\nNot the verified Roblox question list.";task.wait(1) end end)
function shortcuts.refresh()
 for n,b in pairs(shortcuts.buttons) do b.Text=rebinding==n and "Press key (Esc cancels)" or (shortcuts.labels[n]..": "..shortcuts.keys[n].Name) end
 shortcuts.identifyButton.Text="Identify / "..shortcuts.keys.identify.Name
end
for i,n in ipairs({"menu","identify","copy","paste"}) do
 local action=n
 shortcuts.buttons[action]=button(settings,"",((i-1)%2)*230,48+math.floor((i-1)/2)*30,216,27,function() rebinding=action;shortcuts.refresh() end)
end
button(settings,"Reset all shortcuts",0,108,216,27,function()
 for n,k in pairs(shortcuts.defaults) do shortcuts.keys[n]=Enum.KeyCode[k] end
 rebinding=nil;shortcuts.refresh();status.Text="Shortcuts reset";if storage.savePreferences then storage.savePreferences() end
end)
shortcuts.refresh()
button(settings,"Refresh watcher",230,108,216,27,function()
 local p=learningMode.perf
 p.dirty=true;p.refreshAt=0;p.indexAt=0
 p.lastError=nil
 watching=true;monitorBtn.Text="Pause watcher"
 status.Text="Watcher refresh requested; saved portraits unchanged"
end)
-- Credentials are opt-in local plaintext storage; never embedded in source or published.
local connection={file="AnimeHub_Connection_V146.json",remember=false,saved=nil,busy=false,
 supported=type(readfile)=="function" and type(writefile)=="function",note=""}
function connection.valid(url,token)
 return type(url)=="string" and #url<=253 and url:match("^https://[%w%.%-]+$")~=nil
  and type(token)=="string" and #token>=24 and #token<=1024 and not token:find("[%c%s]")
end
function connection.load()
 if not connection.supported then connection.note="Local storage unavailable; manual connection only.";return end
 local ok,raw=pcall(readfile,connection.file)
 if not ok then return end
 if type(raw)~="string" or #raw>4096 then connection.note="Saved connection invalid; enter credentials again.";return end
 local decoded,v=pcall(function()return Http:JSONDecode(raw)end)
 if not decoded or type(v)~="table" then connection.note="Saved connection invalid; enter credentials again.";return end
 if v.forgotten==true then return end
 if v.version~=1 or v.remember~=true or not connection.valid(v.url,v.token) then
  connection.note="Saved connection invalid; enter credentials again.";return
 end
 connection.saved={url=v.url,token=v.token};connection.remember=true
 connection.note="Saved locally (unencrypted)."
end
function connection.save(url,token)
 if not connection.supported then return false end
 local ok,result=pcall(function()
  local raw=Http:JSONEncode({version=1,remember=true,url=url,token=token})
  writefile(connection.file,raw)
  local verified=Http:JSONDecode(readfile(connection.file))
  return type(verified)=="table" and verified.version==1 and verified.remember==true and verified.url==url and verified.token==token
 end)
 if ok and result then
  connection.saved={url=url,token=token};connection.note="Saved locally (unencrypted).";return true
 end
 connection.note="Could not verify save; re-enter next launch if needed."
 return false
end
function connection.forget()
 connection.saved=nil;connection.remember=false
 if not connection.supported then connection.note="Local storage unavailable.";return false end
 -- Clear the contents first, then remove the file when the host supports deletion.
 local ok,result=pcall(function()
  writefile(connection.file,Http:JSONEncode({version=1,forgotten=true}))
  local v=Http:JSONDecode(readfile(connection.file))
  return type(v)=="table" and v.forgotten==true and v.token==nil
 end)
 if ok and result then
  if type(delfile)=="function" then pcall(delfile,connection.file) end
  connection.note="Saved credentials cleared.";return true
 end
 -- A failed overwrite may still allow deletion. Verify absence if possible.
 if type(delfile)=="function" and type(isfile)=="function" then
  pcall(delfile,connection.file)
  local checked,exists=pcall(isfile,connection.file)
  if checked and exists==false then connection.note="Saved credentials cleared.";return true end
 end
 connection.note="Could not clear saved file. Delete it in your host's workspace."
 return false
end
connection.load()
local relayURL=field(settings,"HTTPS vision relay URL",0,138,446,27)
local relayToken=field(settings,"Private ANIMEHUB_TOKEN",0,168,446,27)
local relayLabel=text(settings,relay.state,0,292,446,56,11,C.muted)
if connection.saved then relayURL.Text=connection.saved.url;relayToken.PlaceholderText="Saved token (not displayed)" end
function connection.disconnect()
 relay.enabled=false;relay.generation+=1;relay.token="";relay.url="";connection.busy=false
 relay.state="AI disconnected";identifyNext=false;autoMode.enabled=false;autoMode.allowed=false;autoMode.stopReason="";jointReview=nil;signature=""
end
function connection.connect(url,token,saveRequested)
 if connection.busy or relay.enabled then
  relay.state=connection.busy and "Connecting..." or "Already connected; disconnect to change settings."
  return
 end
 if not connection.valid(url,token) then relay.state="Enter HTTPS Worker origin and a valid private token (24+ characters).";return end
 connection.busy=true;relay.url=url;relay.token=token;relayURL.Text=url;relayToken.Text=""
 relay.generation+=1
 local generation=relay.generation
 relay.state="Testing private relay..."
 task.spawn(function()
  local ok,problem=pcall(function()
   local data,err=relayRequest("/health","GET")
   if not alive or generation~=relay.generation then return end
   if not data or not data.ok then
    relay.state="Connection failed: "..tostring(err or "invalid response");relay.token="";return
   end
   if data.provider~="animetrace" or data.version~=14 or data.revision~=2 then
    relay.state="Deploy V14.4 AnimeTrace Worker first";relay.token="";return
   end
   relay.enabled=true
   autoMode.allowed=data.automationAllowed==true;autoMode.enabled=autoMode.allowed;autoMode.stopReason=""
   if saveRequested and connection.remember then connection.save(url,token) end
   relayToken.PlaceholderText=connection.saved and "Saved token (not displayed)" or "Private ANIMEHUB_TOKEN"
   relay.state=data.gemini and "Relay connected | checking AnimeTrace..." or "Relay connected | Gemini key missing"
   jointReview=nil;signature=""
   local diagnostic,issue=relayRequest("/diagnostics","GET")
   if not alive or generation~=relay.generation then return end
   if diagnostic and diagnostic.ok then
    relay.state=("AnimeTrace reachable | %d enabled models | %.1fs"):format(tonumber(diagnostic.enabledModels) or 0,(tonumber(diagnostic.ms) or 0)/1000)
    if not data.gemini then relay.state=relay.state.." | Gemini key missing" end
   else
    relay.state="AnimeTrace check failed: "..tostring(issue or (diagnostic and ("HTTP "..tostring(diagnostic.http or "?").." / models "..tostring(diagnostic.enabledModels or 0))) or "No reply")
   end
  end)
  if alive and generation==relay.generation then
   connection.busy=false
   if not ok then
    relay.state="Connection check failed."
    if not relay.enabled then relay.token="" end
   end
  end
 end)
end
connection.rememberBtn=button(settings,"Remember: OFF",0,198,216,27,function()
 if not connection.supported then connection.note="Local storage unavailable; manual connection only.";return end
 if connection.busy then return end
 if connection.remember then
  connection.forget();relayToken.PlaceholderText="Private ANIMEHUB_TOKEN"
 else
  connection.remember=true
  if relay.enabled and connection.valid(relay.url,relay.token) then
   connection.save(relay.url,relay.token)
   relayToken.PlaceholderText=connection.saved and "Saved token (not displayed)" or "Private ANIMEHUB_TOKEN"
  else connection.note="Token saved unencrypted after successful connection." end
 end
end)
button(settings,"Forget Credentials",230,198,216,27,function()
 connection.disconnect();connection.forget()
 relayURL.Text="";relayToken.Text="";relayToken.PlaceholderText="Private ANIMEHUB_TOKEN"
end)
connection.connectBtn=button(settings,"Connect AnimeTrace",0,228,216,27,function()
 local url=trim(relayURL.Text):gsub("/+$","")
 local token=trim(relayToken.Text)
 if token=="" and connection.saved and url==connection.saved.url then token=connection.saved.token end
 connection.connect(url,token,connection.remember)
end)
button(settings,"Disconnect AI",230,228,216,27,function()connection.disconnect()end)
text(settings,"Remember stores your token unencrypted on this PC only.",0,258,446,25,11,C.muted)
task.spawn(function()
 while alive do
  connection.rememberBtn.Text=connection.supported and (connection.remember and "Remember: ON" or "Remember: OFF") or "Remember unavailable"
  connection.connectBtn.Text=connection.busy and "Connecting..." or (connection.remember and "Save & Connect" or "Connect AnimeTrace")
  local p=learningMode.perf
  local diag=not watching and "Paused" or (p.lastError and ("Error: "..p.lastError:sub(1,65)) or (p.lastSuccess and ("Last scan %.1fs ago | %d clues"):format(os.clock()-p.lastSuccess,#found) or "Waiting for first scan"))
  relayLabel.Text=relay.state.."\n"..connection.note.."\nPortrait queries: "..relay.used.."/"..relay.limit.."\nWatcher: "..diag
  task.wait(pages.Settings.Visible and .5 or 1.5)
 end
end)
bind(UIS.InputBegan,function(i,processed)
 if i.UserInputType~=Enum.UserInputType.Keyboard then return end
 local k=i.KeyCode
 if rebinding then
  if k~=Enum.KeyCode.Escape and k~=Enum.KeyCode.Unknown then
   for n,assigned in pairs(shortcuts.keys) do
    if n~=rebinding and assigned==k then status.Text="Key already assigned to "..shortcuts.labels[n];return end
   end
   shortcuts.keys[rebinding]=k
  end
  rebinding=nil;shortcuts.refresh()
  if storage.savePreferences then storage.savePreferences() end
  return
 end
 local focused=UIS:GetFocusedTextBox()
 if focused and not focused:IsDescendantOf(gui) then return end
 if processed and k~=shortcuts.keys.copy and k~=shortcuts.keys.paste then return end
 if focused and k~=shortcuts.keys.copy and k~=shortcuts.keys.paste then return end
 if k==shortcuts.keys.menu then open(not frame.Visible)
 elseif k==shortcuts.keys.identify then compareVisible(false)
 elseif k==shortcuts.keys.copy then
  local c=shortcuts.candidate
  if not c or c.signature~=signature or not watching then status.Text="No current unambiguous title";return end
  shortcuts.buffer=c.title
  if type(setclipboard)=="function" then
   local ok=pcall(setclipboard,c.title)
   status.Text=ok and "Copied: "..c.title or "Clipboard unavailable; practice buffer saved"
  else status.Text="Practice buffer saved: "..c.title end
 elseif k==shortcuts.keys.paste then
  if shortcuts.buffer=="" then status.Text="Copy a title first";return end
  show("Practice");open(true);guess.Text=shortcuts.buffer
  status.Text="Pasted into AnimeHub practice; check manually"
 end
end)
-- Only benign UI preferences are persisted. Replay arming and AI permission are never restored.
storage.settingsFile="AnimeHub_Settings_V153.json"
function storage.settings(d,raw)
 return #raw<=16000 and d.version==1 and type(d.key)=="string" and type(d.learning)=="boolean" and type(d.watching)=="boolean" and type(d.visible)=="boolean" and type(d.tab)=="string" and type(d.x)=="number" and type(d.y)=="number" and math.abs(d.x)<=100000 and math.abs(d.y)<=100000
end
function storage.preferences()
 local selected="Auto"
 for n,p in pairs(pages) do if p.Visible then selected=n;break end end
 local p=frame.AbsolutePosition-gui.AbsolutePosition
 local keys={};for n,k in pairs(shortcuts.keys) do keys[n]=k.Name end
 return Http:JSONEncode({version=1,key=keys.menu,shortcuts=keys,learning=learningMode.enabled,watching=watching,visible=frame.Visible,tab=selected,x=p.X,y=p.Y})
end
function storage.savePreferences()
 pcall(function() storage.write(storage.settingsFile,storage.preferences(),storage.settings) end)
end
function storage.restorePreferences()
 local raw=storage.load(storage.settingsFile,storage.settings)
 if not raw then return end
 local d=Http:JSONDecode(raw)
 local used={}
 for _,n in ipairs({"menu","identify","copy","paste"}) do
  local name=type(d.shortcuts)=="table" and d.shortcuts[n] or (n=="menu" and d.key or shortcuts.defaults[n])
  local ok,k=pcall(function()return Enum.KeyCode[name]end)
  if not ok or not k or k==Enum.KeyCode.Unknown or k==Enum.KeyCode.Escape or used[k] then k=Enum.KeyCode[shortcuts.defaults[n]] end
  if used[k] then
   for _,fallback in ipairs({"F6","F7","F8","RightShift","F9","F10"}) do if not used[Enum.KeyCode[fallback]] then k=Enum.KeyCode[fallback];break end end
  end
  shortcuts.keys[n]=k;used[k]=true
 end
 shortcuts.refresh()
 watching=d.watching;monitorBtn.Text=watching and "Pause watcher" or "Resume watcher"
 learningMode.enabled=d.learning and learningMode.canWrite
 if pages[d.tab] then show(d.tab) end
 clamp(d.x,d.y);open(d.visible);learningMode.render()
end
storage.label=text(pages.Learning,"Auto-save: checking local storage",0,332,446,16,10,C.muted)
function storage.checkpoint()
 if storage.busy then return end
 storage.busy=true
 local ok,err=pcall(function()
  local learned=learningMode.save()
  local index=learningMode.indexSave()
  local refs=saveConfirmed()=="Saved locally"
  local recentOK=persistRecent()
  local translationsOK=persistTranslations()
  local prefs=pcall(function()storage.write(storage.settingsFile,storage.preferences(),storage.settings)end)
  assert(learned and index and refs and recentOK and translationsOK and prefs,"One or more files not verified")
 end)
 storage.busy=false
 storage.label.Text=ok and ("Auto-save verified | "..os.date("%H:%M:%S")) or "Auto-save incomplete | check local files"
 storage.label.TextColor3=ok and Color3.fromRGB(115,210,145) or Color3.fromRGB(240,170,90)
 learningMode.render()
end
gui.Destroying:Connect(function() if alive then pcall(storage.checkpoint) end;alive=false;for _,v in ipairs(con) do v:Disconnect() end;table.clear(con) end)
search();advance();show("Auto")
storage.restorePreferences()
storage.checkpoint()
task.spawn(function() while alive do task.wait(30);if alive then storage.checkpoint() end end end)
status.Text=#db.." titles | "..characterCount.." name entries | automatic watcher"
if connection.saved then
 task.defer(function()
  if alive and connection.saved and connection.remember then connection.connect(connection.saved.url,connection.saved.token,false) end
 end)
end
