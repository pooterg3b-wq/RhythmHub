-- AnimeHub V2 | reference and authorized practice clue watcher.
-- Exact matching of user-labeled, visibly displayed image clues; no pixel AI or answer automation.
local Http=game:GetService("HttpService")
local UIS=game:GetService("UserInputService")
local Players=game:GetService("Players")
local parent=Players.LocalPlayer:WaitForChild("PlayerGui")
local db=Http:JSONDecode([==[[{"title":"Naruto","aliases":[],"characters":["Naruto Uzumaki","Sasuke Uchiha","Sakura Haruno","Kakashi Hatake","Gaara","Rock Lee","Neji Hyuga","Hinata Hyuga","Shikamaru Nara","Orochimaru"],"evidence":"Candidate only"},{"title":"Naruto Shippuden","aliases":["Naruto: Shippuden","Naruto Shippuuden"],"characters":["Naruto Uzumaki","Hashirama Senju","Madara Uchiha","Itachi Uchiha","Obito Uchiha","Minato Namikaze","Pain","Nagato","Konan","Killer Bee","Sasuke Uchiha","Kakashi Hatake"],"evidence":"Screenshot inference; exact accepted answer unverified"},{"title":"Boruto: Naruto Next Generations","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Dragon Ball","aliases":[],"characters":["Goku","Bulma","Krillin","Master Roshi","Yamcha","Tien Shinhan","Piccolo"],"evidence":"Candidate only"},{"title":"Dragon Ball Z","aliases":[],"characters":["Goku","Vegeta","Gohan","Piccolo","Trunks","Frieza","Cell","Majin Buu","Krillin"],"evidence":"Candidate only"},{"title":"Dragon Ball Super","aliases":[],"characters":["Goku","Vegeta","Beerus","Whis","Jiren","Goku Black","Zamasu","Hit","Broly"],"evidence":"Candidate only"},{"title":"One Piece","aliases":[],"characters":["Monkey D. Luffy","Roronoa Zoro","Nami","Sanji","Usopp","Tony Tony Chopper","Nico Robin","Franky","Brook","Jinbe","Trafalgar Law","Portgas D. Ace","Shanks","Boa Hancock","Buggy","Kaido"],"evidence":"Candidate only"},{"title":"Bleach","aliases":[],"characters":["Ichigo Kurosaki","Rukia Kuchiki","Orihime Inoue","Uryu Ishida","Renji Abarai","Sosuke Aizen","Byakuya Kuchiki","Kenpachi Zaraki","Kisuke Urahara","Yoruichi Shihoin"],"evidence":"Candidate only"},{"title":"Pokémon","aliases":["Pokemon","Pocket Monsters"],"characters":["Dragonite","Ash Ketchum","Pikachu","Misty","Brock","Jessie","James","Meowth","Charizard","Mewtwo","Dawn","Serena","Goh","Cynthia","Iris","May","Gary Oak","Squirtle","Bulbasaur","Eevee"],"evidence":"Screenshot inference; exact accepted answer unverified"},{"title":"Digimon Adventure","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Yu-Gi-Oh!","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Hunter x Hunter","aliases":["HxH","Hunter × Hunter"],"characters":["Gon Freecss","Killua Zoldyck","Kurapika","Leorio","Hisoka","Chrollo Lucilfer","Meruem","Neferpitou","Biscuit Krueger"],"evidence":"Candidate only"},{"title":"Death Note","aliases":[],"characters":["Light Yagami","L Lawliet","Ryuk","Misa Amane","Near","Mello","Rem","Soichiro Yagami"],"evidence":"Candidate only"},{"title":"Attack on Titan","aliases":["Shingeki no Kyojin","AOT"],"characters":["Eren Yeager","Mikasa Ackerman","Armin Arlert","Levi Ackerman","Erwin Smith","Hange Zoe","Reiner Braun","Annie Leonhart","Jean Kirstein","Sasha Blouse","Zeke Yeager"],"evidence":"Candidate only"},{"title":"Demon Slayer","aliases":["Kimetsu no Yaiba"],"characters":["Tanjiro Kamado","Nezuko Kamado","Zenitsu Agatsuma","Inosuke Hashibira","Giyu Tomioka","Shinobu Kocho","Kyojuro Rengoku","Tengen Uzui","Muzan Kibutsuji","Akaza","Doma"],"evidence":"Candidate only"},{"title":"Jujutsu Kaisen","aliases":["JJK"],"characters":["Yuji Itadori","Satoru Gojo","Megumi Fushiguro","Nobara Kugisaki","Ryomen Sukuna","Yuta Okkotsu","Suguru Geto","Maki Zenin","Toji Fushiguro","Kento Nanami","Mahito"],"evidence":"Candidate only"},{"title":"My Hero Academia","aliases":["Boku no Hero Academia","MHA"],"characters":["Izuku Midoriya","Deku","Katsuki Bakugo","Shoto Todoroki","All Might","Ochaco Uraraka","Shota Aizawa","Tomura Shigaraki","Himiko Toga","Dabi"],"evidence":"Candidate only"},{"title":"One Punch Man","aliases":[],"characters":["Saitama","Genos","Tatsumaki","Fubuki","Garou","King","Speed-o'-Sound Sonic","Bang"],"evidence":"Candidate only"},{"title":"Chainsaw Man","aliases":[],"characters":["Denji","Power","Makima","Aki Hayakawa","Pochita","Kobeni Higashiyama","Himeno","Reze"],"evidence":"Candidate only"},{"title":"Tokyo Ghoul","aliases":[],"characters":["Ken Kaneki","Touka Kirishima","Rize Kamishiro","Juuzou Suzuya","Hideyoshi Nagachika"],"evidence":"Candidate only"},{"title":"Tokyo Revengers","aliases":[],"characters":["Takemichi Hanagaki","Manjiro Sano","Mikey","Draken","Ken Ryuguji","Chifuyu Matsuno"],"evidence":"Candidate only"},{"title":"Black Clover","aliases":[],"characters":["Asta","Yuno","Noelle Silva","Yami Sukehiro","Julius Novachrono","Luck Voltia"],"evidence":"Candidate only"},{"title":"Fairy Tail","aliases":[],"characters":["Natsu Dragneel","Lucy Heartfilia","Erza Scarlet","Gray Fullbuster","Happy","Wendy Marvell","Jellal Fernandes"],"evidence":"Candidate only"},{"title":"Fullmetal Alchemist","aliases":[],"characters":["Edward Elric","Alphonse Elric","Roy Mustang","Winry Rockbell"],"evidence":"Candidate only"},{"title":"Fullmetal Alchemist: Brotherhood","aliases":["FMAB"],"characters":["Edward Elric","Alphonse Elric","Roy Mustang","Riza Hawkeye","Winry Rockbell","Ling Yao","Scar","Greed"],"evidence":"Candidate only"},{"title":"Sword Art Online","aliases":[],"characters":["Kirito","Asuna","Kazuto Kirigaya","Sinon","Leafa","Alice Zuberg"],"evidence":"Candidate only"},{"title":"JoJo's Bizarre Adventure","aliases":["JoJo","JJBA"],"characters":["Jonathan Joestar","Joseph Joestar","Jotaro Kujo","Josuke Higashikata","Giorno Giovanna","Jolyne Cujoh","Dio Brando","Bruno Bucciarati","Yoshikage Kira"],"evidence":"Candidate only"},{"title":"Spy x Family","aliases":["SPY×FAMILY"],"characters":["Anya Forger","Loid Forger","Yor Forger","Bond Forger","Damian Desmond","Becky Blackbell"],"evidence":"Candidate only"},{"title":"Solo Leveling","aliases":["Ore dake Level Up na Ken"],"characters":["Sung Jinwoo","Cha Hae-In","Igris","Beru","Yoo Jinho"],"evidence":"Candidate only"},{"title":"Dandadan","aliases":[],"characters":["Momo Ayase","Okarun","Ken Takakura","Turbo Granny","Aira Shiratori","Jiji"],"evidence":"Candidate only"},{"title":"Kaiju No. 8","aliases":[],"characters":["Kafka Hibino","Mina Ashiro","Reno Ichikawa","Kikoru Shinomiya","Soshiro Hoshina"],"evidence":"Candidate only"},{"title":"Blue Lock","aliases":[],"characters":["Yoichi Isagi","Meguru Bachira","Seishiro Nagi","Rin Itoshi","Hyoma Chigiri","Shoei Barou","Reo Mikage","Jinpachi Ego"],"evidence":"Candidate only"},{"title":"Haikyu!!","aliases":["Haikyuu","Haikyu"],"characters":["Shoyo Hinata","Tobio Kageyama","Kei Tsukishima","Toru Oikawa","Kenma Kozume","Kotaro Bokuto"],"evidence":"Candidate only"},{"title":"Kuroko's Basketball","aliases":[],"characters":["Tetsuya Kuroko","Taiga Kagami","Ryota Kise","Daiki Aomine","Seijuro Akashi"],"evidence":"Candidate only"},{"title":"Slam Dunk","aliases":[],"characters":["Hanamichi Sakuragi","Kaede Rukawa","Takenori Akagi"],"evidence":"Candidate only"},{"title":"The Seven Deadly Sins","aliases":["Nanatsu no Taizai"],"characters":["Meliodas","Ban","Diane","Escanor","Elizabeth Liones","Merlin","Gowther"],"evidence":"Candidate only"},{"title":"Fire Force","aliases":[],"characters":["Shinra Kusakabe","Arthur Boyle","Tamaki Kotatsu","Benimaru Shinmon"],"evidence":"Candidate only"},{"title":"Soul Eater","aliases":[],"characters":["Maka Albarn","Soul Evans","Death the Kid","Black Star","Tsubaki Nakatsukasa","Crona"],"evidence":"Candidate only"},{"title":"Mob Psycho 100","aliases":[],"characters":["Shigeo Kageyama","Mob","Arataka Reigen","Ritsu Kageyama","Dimple"],"evidence":"Candidate only"},{"title":"Dr. Stone","aliases":[],"characters":["Senku Ishigami","Taiju Oki","Yuzuriha Ogawa","Kohaku","Gen Asagiri","Tsukasa Shishio"],"evidence":"Candidate only"},{"title":"The Promised Neverland","aliases":[],"characters":["Emma","Norman","Ray","Isabella"],"evidence":"Candidate only"},{"title":"Assassination Classroom","aliases":[],"characters":["Koro-sensei","Nagisa Shiota","Karma Akabane","Kaede Kayano"],"evidence":"Candidate only"},{"title":"Akame ga Kill!","aliases":[],"characters":["Akame","Tatsumi","Esdeath","Mine","Leone"],"evidence":"Candidate only"},{"title":"Vinland Saga","aliases":[],"characters":["Thorfinn","Askeladd","Canute","Thorkell"],"evidence":"Candidate only"},{"title":"Berserk","aliases":[],"characters":["Guts","Griffith","Casca","Puck"],"evidence":"Candidate only"},{"title":"Code Geass","aliases":[],"characters":["Lelouch Lamperouge","C.C.","Suzaku Kururugi","Kallen Stadtfeld"],"evidence":"Candidate only"},{"title":"Cowboy Bebop","aliases":[],"characters":["Spike Spiegel","Jet Black","Faye Valentine","Edward Wong","Ein"],"evidence":"Candidate only"},{"title":"Neon Genesis Evangelion","aliases":[],"characters":["Shinji Ikari","Rei Ayanami","Asuka Langley","Misato Katsuragi","Kaworu Nagisa"],"evidence":"Candidate only"},{"title":"Gintama","aliases":[],"characters":["Gintoki Sakata","Kagura","Shinpachi Shimura","Toshiro Hijikata","Sogo Okita"],"evidence":"Candidate only"},{"title":"Inuyasha","aliases":[],"characters":["Inuyasha","Kagome Higurashi","Sesshomaru","Kikyo","Miroku","Sango"],"evidence":"Candidate only"},{"title":"Sailor Moon","aliases":[],"characters":["Usagi Tsukino","Ami Mizuno","Rei Hino","Makoto Kino","Minako Aino","Mamoru Chiba"],"evidence":"Candidate only"},{"title":"Cardcaptor Sakura","aliases":[],"characters":["Sakura Kinomoto","Syaoran Li","Tomoyo Daidouji","Keroberos"],"evidence":"Candidate only"},{"title":"Detective Conan","aliases":["Case Closed"],"characters":["Conan Edogawa","Shinichi Kudo","Ran Mouri","Ai Haibara","Kogoro Mouri"],"evidence":"Candidate only"},{"title":"Lupin the Third","aliases":[],"characters":["Arsene Lupin III","Daisuke Jigen","Goemon Ishikawa","Fujiko Mine"],"evidence":"Candidate only"},{"title":"Doraemon","aliases":[],"characters":["Doraemon","Nobita Nobi","Shizuka Minamoto","Gian","Suneo"],"evidence":"Candidate only"},{"title":"Crayon Shin-chan","aliases":[],"characters":["Shinnosuke Nohara","Misae Nohara","Hiroshi Nohara"],"evidence":"Candidate only"},{"title":"Fist of the North Star","aliases":[],"characters":["Kenshiro","Raoh","Toki"],"evidence":"Candidate only"},{"title":"Saint Seiya","aliases":[],"characters":["Pegasus Seiya","Dragon Shiryu","Cygnus Hyoga","Phoenix Ikki"],"evidence":"Candidate only"},{"title":"Yu Yu Hakusho","aliases":[],"characters":["Yusuke Urameshi","Kazuma Kuwabara","Kurama","Hiei","Toguro"],"evidence":"Candidate only"},{"title":"Rurouni Kenshin","aliases":[],"characters":["Kenshin Himura","Kaoru Kamiya","Sanosuke Sagara","Makoto Shishio"],"evidence":"Candidate only"},{"title":"Trigun","aliases":[],"characters":["Vash the Stampede","Nicholas D. Wolfwood","Meryl Stryfe"],"evidence":"Candidate only"},{"title":"Samurai Champloo","aliases":[],"characters":["Mugen","Jin","Fuu"],"evidence":"Candidate only"},{"title":"Black Butler","aliases":[],"characters":["Ciel Phantomhive","Sebastian Michaelis","Grell Sutcliff"],"evidence":"Candidate only"},{"title":"Noragami","aliases":[],"characters":["Yato","Hiyori Iki","Yukine"],"evidence":"Candidate only"},{"title":"Blue Exorcist","aliases":[],"characters":["Rin Okumura","Yukio Okumura","Shiemi Moriyama"],"evidence":"Candidate only"},{"title":"Seraph of the End","aliases":[],"characters":["Yuichiro Hyakuya","Mikaela Hyakuya","Shinoa Hiragi"],"evidence":"Candidate only"},{"title":"Bungo Stray Dogs","aliases":[],"characters":["Atsushi Nakajima","Osamu Dazai","Chuya Nakahara","Ryunosuke Akutagawa","Doppo Kunikida"],"evidence":"Candidate only"},{"title":"Durarara!!","aliases":[],"characters":["Izaya Orihara","Shizuo Heiwajima","Celty Sturluson","Mikado Ryugamine"],"evidence":"Candidate only"},{"title":"Psycho-Pass","aliases":[],"characters":["Akane Tsunemori","Shinya Kogami","Shogo Makishima"],"evidence":"Candidate only"},{"title":"Steins;Gate","aliases":[],"characters":["Rintaro Okabe","Kurisu Makise","Mayuri Shiina","Itaru Hashida"],"evidence":"Candidate only"},{"title":"Parasyte: The Maxim","aliases":[],"characters":["Shinichi Izumi","Migi","Satomi Murano"],"evidence":"Candidate only"},{"title":"Monster","aliases":[],"characters":["Kenzo Tenma","Johan Liebert","Nina Fortner"],"evidence":"Candidate only"},{"title":"Erased","aliases":["Boku dake ga Inai Machi"],"characters":["Satoru Fujinuma","Kayo Hinazuki"],"evidence":"Candidate only"},{"title":"Another","aliases":[],"characters":["Mei Misaki","Koichi Sakakibara"],"evidence":"Candidate only"},{"title":"Higurashi: When They Cry","aliases":[],"characters":["Keiichi Maebara","Rena Ryugu","Mion Sonozaki","Rika Furude"],"evidence":"Candidate only"},{"title":"Elfen Lied","aliases":[],"characters":["Lucy","Nyu","Kouta"],"evidence":"Candidate only"},{"title":"Devilman Crybaby","aliases":[],"characters":["Akira Fudo","Ryo Asuka","Miki Makimura"],"evidence":"Candidate only"},{"title":"Death Parade","aliases":[],"characters":["Decim","Chiyuki","Nona"],"evidence":"Candidate only"},{"title":"Terror in Resonance","aliases":[],"characters":["Nine","Twelve","Lisa Mishima"],"evidence":"Candidate only"},{"title":"Hellsing Ultimate","aliases":[],"characters":["Alucard","Seras Victoria","Integra Hellsing"],"evidence":"Candidate only"},{"title":"Claymore","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"D.Gray-man","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Magi: The Labyrinth of Magic","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"The Ancient Magus' Bride","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Fate/stay night","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Fate/Zero","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Fate/stay night: Unlimited Blade Works","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Re:Zero","aliases":["Re:Zero - Starting Life in Another World"],"characters":["Subaru Natsuki","Emilia","Rem","Ram","Beatrice","Echidna","Reinhard van Astrea"],"evidence":"Candidate only"},{"title":"Konosuba","aliases":["Kono Subarashii Sekai ni Shukufuku wo!"],"characters":["Kazuma Satou","Aqua","Megumin","Darkness","Wiz"],"evidence":"Candidate only"},{"title":"Overlord","aliases":[],"characters":["Ainz Ooal Gown","Albedo","Shalltear Bloodfallen","Demiurge"],"evidence":"Candidate only"},{"title":"That Time I Got Reincarnated as a Slime","aliases":["Tensei Shitara Slime Datta Ken","Tensura"],"characters":["Rimuru Tempest","Milim Nava","Benimaru","Shion","Diablo"],"evidence":"Candidate only"},{"title":"Mushoku Tensei","aliases":[],"characters":["Rudeus Greyrat","Roxy Migurdia","Eris Boreas Greyrat","Sylphiette"],"evidence":"Candidate only"},{"title":"No Game No Life","aliases":[],"characters":["Sora","Shiro","Jibril","Stephanie Dola"],"evidence":"Candidate only"},{"title":"The Rising of the Shield Hero","aliases":[],"characters":["Naofumi Iwatani","Raphtalia","Filo"],"evidence":"Candidate only"},{"title":"The Eminence in Shadow","aliases":[],"characters":["Cid Kagenou","Shadow","Alpha","Beta","Delta"],"evidence":"Candidate only"},{"title":"The Saga of Tanya the Evil","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Log Horizon","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"The Devil Is a Part-Timer!","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Cautious Hero","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Tsukimichi: Moonlit Fantasy","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Sword Art Online Alternative: Gun Gale Online","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Grimgar of Fantasy and Ash","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Is It Wrong to Try to Pick Up Girls in a Dungeon?","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Frieren: Beyond Journey's End","aliases":["Sousou no Frieren"],"characters":["Frieren","Fern","Stark","Himmel","Heiter","Eisen"],"evidence":"Candidate only"},{"title":"The Apothecary Diaries","aliases":["Kusuriya no Hitorigoto"],"characters":["Maomao","Jinshi","Gaoshun","Gyokuyou"],"evidence":"Candidate only"},{"title":"Delicious in Dungeon","aliases":["Dungeon Meshi"],"characters":["Laios Touden","Marcille Donato","Chilchuck Tims","Senshi","Falin Touden"],"evidence":"Candidate only"},{"title":"Made in Abyss","aliases":[],"characters":["Riko","Reg","Nanachi","Bondrewd"],"evidence":"Candidate only"},{"title":"To Your Eternity","aliases":[],"characters":["Fushi","March","Gugu","Tonari"],"evidence":"Candidate only"},{"title":"Land of the Lustrous","aliases":[],"characters":["Phosphophyllite","Cinnabar","Diamond","Bort"],"evidence":"Candidate only"},{"title":"Ranking of Kings","aliases":[],"characters":["Bojji","Kage","Daida","Hiling"],"evidence":"Candidate only"},{"title":"Dororo","aliases":[],"characters":["Hyakkimaru","Dororo"],"evidence":"Candidate only"},{"title":"Golden Kamuy","aliases":[],"characters":["Saichi Sugimoto","Asirpa","Yoshitake Shiraishi","Ogata Hyakunosuke"],"evidence":"Candidate only"},{"title":"Kingdom","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Hell's Paradise","aliases":[],"characters":["Gabimaru","Yamada Asaemon Sagiri","Yuzuriha"],"evidence":"Candidate only"},{"title":"Mashle: Magic and Muscles","aliases":[],"characters":["Mash Burnedead","Finn Ames","Lance Crown","Dot Barrett","Lemon Irvine"],"evidence":"Candidate only"},{"title":"Undead Unluck","aliases":[],"characters":["Andy","Fuuko Izumo","Juiz"],"evidence":"Candidate only"},{"title":"Shangri-La Frontier","aliases":[],"characters":["Sunraku","Rakuro Hizutome","Pencilgon","Oikatzo"],"evidence":"Candidate only"},{"title":"Wind Breaker","aliases":[],"characters":["Haruka Sakura","Hajime Umemiya","Hayato Suo"],"evidence":"Candidate only"},{"title":"Sakamoto Days","aliases":[],"characters":["Taro Sakamoto","Shin Asakura","Lu Shaotang","Nagumo"],"evidence":"Candidate only"},{"title":"Gachiakuta","aliases":[],"characters":["Rudo","Enjin","Zanka","Riyo"],"evidence":"Candidate only"},{"title":"Wistoria: Wand and Sword","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"The Elusive Samurai","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"World Trigger","aliases":[],"characters":["Osamu Mikumo","Yuma Kuga","Chika Amatori","Yuichi Jin"],"evidence":"Candidate only"},{"title":"Katekyo Hitman Reborn!","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Toriko","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Beelzebub","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Food Wars!","aliases":["Shokugeki no Soma"],"characters":["Soma Yukihira","Erina Nakiri","Megumi Tadokoro","Takumi Aldini"],"evidence":"Candidate only"},{"title":"Initial D","aliases":[],"characters":["Takumi Fujiwara","Keisuke Takahashi","Ryosuke Takahashi"],"evidence":"Candidate only"},{"title":"Hajime no Ippo","aliases":[],"characters":["Ippo Makunouchi","Mamoru Takamura","Ichiro Miyata"],"evidence":"Candidate only"},{"title":"Ace of Diamond","aliases":[],"characters":["Eijun Sawamura","Satoru Furuya","Kazuya Miyuki"],"evidence":"Candidate only"},{"title":"Free!","aliases":[],"characters":["Haruka Nanase","Makoto Tachibana","Rin Matsuoka"],"evidence":"Candidate only"},{"title":"Yuri!!! on Ice","aliases":[],"characters":["Yuri Katsuki","Victor Nikiforov","Yuri Plisetsky"],"evidence":"Candidate only"},{"title":"Sk8 the Infinity","aliases":[],"characters":["Reki Kyan","Langa Hasegawa","Adam"],"evidence":"Candidate only"},{"title":"Run with the Wind","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Ao Ashi","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Yowamushi Pedal","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Eyeshield 21","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Captain Tsubasa","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Chihayafuru","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Your Lie in April","aliases":[],"characters":["Kosei Arima","Kaori Miyazono","Tsubaki Sawabe"],"evidence":"Candidate only"},{"title":"Clannad","aliases":[],"characters":["Tomoya Okazaki","Nagisa Furukawa","Ushio Okazaki"],"evidence":"Candidate only"},{"title":"Toradora!","aliases":[],"characters":["Taiga Aisaka","Ryuji Takasu","Minori Kushieda"],"evidence":"Candidate only"},{"title":"Kaguya-sama: Love Is War","aliases":[],"characters":["Kaguya Shinomiya","Miyuki Shirogane","Chika Fujiwara","Yu Ishigami"],"evidence":"Candidate only"},{"title":"Horimiya","aliases":[],"characters":["Kyoko Hori","Izumi Miyamura"],"evidence":"Candidate only"},{"title":"Fruits Basket","aliases":[],"characters":["Tohru Honda","Kyo Sohma","Yuki Sohma","Shigure Sohma"],"evidence":"Candidate only"},{"title":"Kimi ni Todoke","aliases":[],"characters":["Sawako Kuronuma","Shota Kazehaya"],"evidence":"Candidate only"},{"title":"My Dress-Up Darling","aliases":[],"characters":["Marin Kitagawa","Wakana Gojo"],"evidence":"Candidate only"},{"title":"Rascal Does Not Dream of Bunny Girl Senpai","aliases":[],"characters":["Mai Sakurajima","Sakuta Azusagawa","Kaede Azusagawa"],"evidence":"Candidate only"},{"title":"The Quintessential Quintuplets","aliases":[],"characters":["Futaro Uesugi","Ichika Nakano","Nino Nakano","Miku Nakano","Yotsuba Nakano","Itsuki Nakano"],"evidence":"Candidate only"},{"title":"Rent-a-Girlfriend","aliases":[],"characters":["Kazuya Kinoshita","Chizuru Mizuhara","Mami Nanami","Ruka Sarashina"],"evidence":"Candidate only"},{"title":"Komi Can't Communicate","aliases":[],"characters":["Shoko Komi","Hitohito Tadano","Najimi Osana"],"evidence":"Candidate only"},{"title":"Don't Toy with Me, Miss Nagatoro","aliases":[],"characters":["Hayase Nagatoro","Naoto Hachioji"],"evidence":"Candidate only"},{"title":"My Teen Romantic Comedy SNAFU","aliases":[],"characters":["Hachiman Hikigaya","Yukino Yukinoshita","Yui Yuigahama"],"evidence":"Candidate only"},{"title":"Love, Chunibyo & Other Delusions","aliases":["Chuunibyou demo Koi ga Shitai!"],"characters":["Rikka Takanashi","Yuta Togashi","Sanae Dekomori","Shinka Nibutani"],"evidence":"Candidate only"},{"title":"K-On!","aliases":[],"characters":["Yui Hirasawa","Mio Akiyama","Ritsu Tainaka","Tsumugi Kotobuki","Azusa Nakano"],"evidence":"Candidate only"},{"title":"Bocchi the Rock!","aliases":[],"characters":["Hitori Gotoh","Nijika Ijichi","Ryo Yamada","Ikuyo Kita"],"evidence":"Candidate only"},{"title":"Lucky Star","aliases":[],"characters":["Konata Izumi","Kagami Hiiragi","Tsukasa Hiiragi"],"evidence":"Candidate only"},{"title":"Nichijou","aliases":[],"characters":["Yuuko Aioi","Mio Naganohara","Mai Minakami","Nano Shinonome"],"evidence":"Candidate only"},{"title":"Azumanga Daioh","aliases":[],"characters":["Chiyo Mihama","Ayumu Kasuga","Osaka","Sakaki"],"evidence":"Candidate only"},{"title":"The Melancholy of Haruhi Suzumiya","aliases":[],"characters":["Haruhi Suzumiya","Kyon","Yuki Nagato"],"evidence":"Candidate only"},{"title":"The Disastrous Life of Saiki K.","aliases":["Saiki Kusuo no Psi-nan"],"characters":["Kusuo Saiki","Riki Nendo","Shun Kaido","Kokomi Teruhashi"],"evidence":"Candidate only"},{"title":"Grand Blue Dreaming","aliases":[],"characters":["Iori Kitahara","Kohei Imamura","Chisa Kotegawa"],"evidence":"Candidate only"},{"title":"Hinamatsuri","aliases":[],"characters":["Hina","Yoshifumi Nitta","Anzu"],"evidence":"Candidate only"},{"title":"Asobi Asobase","aliases":[],"characters":["Hanako Honda","Olivia","Kasumi Nomura"],"evidence":"Candidate only"},{"title":"Daily Lives of High School Boys","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Welcome to the NHK","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"March Comes in Like a Lion","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Violet Evergarden","aliases":[],"characters":["Violet Evergarden","Gilbert Bougainvillea","Claudia Hodgins"],"evidence":"Candidate only"},{"title":"Anohana","aliases":[],"characters":["Menma","Meiko Honma","Jinta Yadomi"],"evidence":"Candidate only"},{"title":"Angel Beats!","aliases":[],"characters":["Yuzuru Otonashi","Kanade Tachibana","Yuri Nakamura"],"evidence":"Candidate only"},{"title":"Charlotte","aliases":[],"characters":["Yu Otosaka","Nao Tomori"],"evidence":"Candidate only"},{"title":"Plastic Memories","aliases":[],"characters":["Isla","Tsukasa Mizugaki"],"evidence":"Candidate only"},{"title":"A Silent Voice","aliases":["Koe no Katachi"],"characters":["Shoya Ishida","Shoko Nishimiya"],"evidence":"Candidate only"},{"title":"Your Name","aliases":["Kimi no Na wa"],"characters":["Taki Tachibana","Mitsuha Miyamizu"],"evidence":"Candidate only"},{"title":"Weathering with You","aliases":[],"characters":["Hodaka Morishima","Hina Amano"],"evidence":"Candidate only"},{"title":"Suzume","aliases":[],"characters":["Suzume Iwato","Sota Munakata"],"evidence":"Candidate only"},{"title":"Spirited Away","aliases":[],"characters":["Chihiro Ogino","Haku","No-Face","Yubaba"],"evidence":"Candidate only"},{"title":"Howl's Moving Castle","aliases":[],"characters":["Howl Jenkins Pendragon","Sophie Hatter","Calcifer"],"evidence":"Candidate only"},{"title":"Princess Mononoke","aliases":[],"characters":["San","Ashitaka","Lady Eboshi"],"evidence":"Candidate only"},{"title":"My Neighbor Totoro","aliases":[],"characters":["Totoro","Satsuki Kusakabe","Mei Kusakabe"],"evidence":"Candidate only"},{"title":"Kiki's Delivery Service","aliases":[],"characters":["Kiki","Jiji","Tombo"],"evidence":"Candidate only"},{"title":"Ponyo","aliases":[],"characters":["Ponyo","Sosuke"],"evidence":"Candidate only"},{"title":"Grave of the Fireflies","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Akira","aliases":[],"characters":["Shotaro Kaneda","Tetsuo Shima"],"evidence":"Candidate only"},{"title":"Ghost in the Shell","aliases":[],"characters":["Motoko Kusanagi","Batou","Togusa"],"evidence":"Candidate only"},{"title":"Perfect Blue","aliases":[],"characters":["Mima Kirigoe","Rumi Hidaka"],"evidence":"Candidate only"},{"title":"Paprika","aliases":[],"characters":["Atsuko Chiba","Paprika"],"evidence":"Candidate only"},{"title":"Cyberpunk: Edgerunners","aliases":[],"characters":["David Martinez","Lucy Kushinada","Rebecca","Maine","Dorio","Kiwi","Pilar","Falco"],"evidence":"Candidate only"},{"title":"86 Eighty-Six","aliases":[],"characters":["Shinei Nouzen","Vladilena Milize"],"evidence":"Candidate only"},{"title":"Gurren Lagann","aliases":[],"characters":["Simon","Kamina","Yoko Littner","Nia Teppelin"],"evidence":"Candidate only"},{"title":"Kill la Kill","aliases":[],"characters":["Ryuko Matoi","Satsuki Kiryuin","Mako Mankanshoku","Senketsu"],"evidence":"Candidate only"},{"title":"Darling in the Franxx","aliases":[],"characters":["Zero Two","Hiro","Ichigo"],"evidence":"Candidate only"},{"title":"FLCL","aliases":[],"characters":["Haruko Haruhara","Naota Nandaba"],"evidence":"Candidate only"},{"title":"Puella Magi Madoka Magica","aliases":[],"characters":["Madoka Kaname","Homura Akemi","Sayaka Miki","Mami Tomoe","Kyubey"],"evidence":"Candidate only"},{"title":"Revolutionary Girl Utena","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Nana","aliases":[],"characters":["Nana Osaki","Nana Komatsu","Ren Honjo"],"evidence":"Candidate only"},{"title":"Paradise Kiss","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Beck: Mongolian Chop Squad","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Banana Fish","aliases":[],"characters":["Ash Lynx","Eiji Okumura"],"evidence":"Candidate only"},{"title":"Great Teacher Onizuka","aliases":[],"characters":["Eikichi Onizuka"],"evidence":"Candidate only"},{"title":"Odd Taxi","aliases":[],"characters":["Hiroshi Odokawa","Miho Shirakawa"],"evidence":"Candidate only"},{"title":"The Tatami Galaxy","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Mushishi","aliases":[],"characters":["Ginko"],"evidence":"Candidate only"},{"title":"Natsume's Book of Friends","aliases":[],"characters":["Takashi Natsume","Nyanko-sensei"],"evidence":"Candidate only"},{"title":"Kino's Journey","aliases":[],"characters":["Kino","Hermes"],"evidence":"Candidate only"},{"title":"Serial Experiments Lain","aliases":[],"characters":["Lain Iwakura"],"evidence":"Candidate only"},{"title":"Texhnolyze","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Ergo Proxy","aliases":[],"characters":["Re-l Mayer","Vincent Law","Pino"],"evidence":"Candidate only"},{"title":"Baccano!","aliases":[],"characters":["Isaac Dian","Miria Harvent","Firo Prochainezo"],"evidence":"Candidate only"},{"title":"Black Lagoon","aliases":[],"characters":["Revy","Rock","Dutch","Benny"],"evidence":"Candidate only"},{"title":"Dorohedoro","aliases":[],"characters":["Caiman","Nikaido","En","Shin","Noi"],"evidence":"Candidate only"},{"title":"FLCL Progressive","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Trigun Stampede","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Akudama Drive","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Pluto","aliases":[],"characters":["Gesicht","Atom","Uran"],"evidence":"Candidate only"},{"title":"Heavenly Delusion","aliases":[],"characters":["Maru","Kiruko"],"evidence":"Candidate only"},{"title":"Summer Time Rendering","aliases":[],"characters":["Shinpei Ajiro","Ushio Kofune"],"evidence":"Candidate only"},{"title":"Oshi no Ko","aliases":["My Star"],"characters":["Ai Hoshino","Aqua Hoshino","Ruby Hoshino","Kana Arima","Akane Kurokawa"],"evidence":"Candidate only"},{"title":"Lycoris Recoil","aliases":[],"characters":["Chisato Nishikigi","Takina Inoue"],"evidence":"Candidate only"},{"title":"Zom 100: Bucket List of the Dead","aliases":[],"characters":["Akira Tendo","Shizuka Mikazuki"],"evidence":"Candidate only"},{"title":"Call of the Night","aliases":[],"characters":["Nazuna Nanakusa","Ko Yamori"],"evidence":"Candidate only"},{"title":"The Case Study of Vanitas","aliases":[],"characters":["Vanitas","Noe Archiviste","Jeanne"],"evidence":"Candidate only"},{"title":"The Way of the Househusband","aliases":[],"characters":["Tatsu","Miku"],"evidence":"Candidate only"},{"title":"The 100 Girlfriends Who Really, Really, Really, Really, Really Love You","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Insomniacs After School","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Blue Box","aliases":[],"characters":["Taiki Inomata","Chinatsu Kano","Hina Chono"],"evidence":"Candidate only"},{"title":"A Sign of Affection","aliases":[],"characters":["Yuki Itose","Itsuomi Nagi"],"evidence":"Candidate only"},{"title":"Skip and Loafer","aliases":[],"characters":["Mitsumi Iwakura","Sousuke Shima"],"evidence":"Candidate only"},{"title":"Wotakoi: Love Is Hard for Otaku","aliases":[],"characters":["Narumi Momose","Hirotaka Nifuji"],"evidence":"Candidate only"},{"title":"Ouran High School Host Club","aliases":[],"characters":["Haruhi Fujioka","Tamaki Suoh","Kyoya Ootori"],"evidence":"Candidate only"},{"title":"Maid Sama!","aliases":[],"characters":["Misaki Ayuzawa","Takumi Usui"],"evidence":"Candidate only"},{"title":"Lovely Complex","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"School Rumble","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Rosario + Vampire","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Danganronpa: The Animation","aliases":[],"characters":["Makoto Naegi","Kyoko Kirigiri","Junko Enoshima","Monokuma"],"evidence":"Candidate only"},{"title":"High School DxD","aliases":[],"characters":["Issei Hyoudou","Rias Gremory","Akeno Himejima"],"evidence":"Candidate only"},{"title":"Highschool of the Dead","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Future Diary","aliases":[],"characters":["Yuno Gasai","Yukiteru Amano"],"evidence":"Candidate only"},{"title":"Deadman Wonderland","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Darwin's Game","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Tomodachi Game","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Classroom of the Elite","aliases":[],"characters":["Kiyotaka Ayanokoji","Suzune Horikita","Kei Karuizawa"],"evidence":"Candidate only"},{"title":"Kakegurui","aliases":[],"characters":["Yumeko Jabami","Mary Saotome","Kirari Momobami"],"evidence":"Candidate only"},{"title":"Talentless Nana","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"The God of High School","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Tower of God","aliases":[],"characters":["Twenty-Fifth Bam","Khun Aguero Agnis","Rak Wraithraiser","Rachel"],"evidence":"Candidate only"},{"title":"Noblesse","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Ajin: Demi-Human","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Inuyashiki","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Zatch Bell!","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Shaman King","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Medabots","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Beyblade","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Bakugan Battle Brawlers","aliases":[],"characters":[],"evidence":"Candidate only"},{"title":"Little Witch Academia","aliases":[],"characters":["Atsuko Kagari","Akko","Lotte Jansson","Sucy Manbavaran","Diana Cavendish"],"evidence":"Candidate only"}]]==])

local old=parent:FindFirstChild("AnimeHubReference")
if old then old:Destroy() end
local env=_G
local memory=type(env.AnimeHubClues)=="table" and env.AnimeHubClues or {}
env.AnimeHubClues=memory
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
local title=text(frame,"ANIMEHUB  /  V3",12,4,355,31,19);title.Active=true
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
local key=Enum.KeyCode.RightShift;local rebinding=false
local tabs,pages={},{}
local function show(n)
 for k,p in pairs(pages) do p.Visible=k==n;tabs[k].BackgroundColor3=k==n and C.red or C.panel end
end
local names={"Auto","Lookup","Clues","Practice","Settings"}
for i,n in ipairs(names) do local name=n
 local p=new("Frame",frame,{Position=UDim2.fromOffset(12,98),Size=UDim2.fromOffset(446,348),BackgroundTransparency=1,Visible=false})
 pages[name]=p;tabs[name]=button(frame,name,12+(i-1)*90,60,86,30,function() show(name) end)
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
 if #hits==0 then lines[#lines+1]="No known match. Try another clue or a shorter name." end
 out.Text=table.concat(lines,"\n");scroll.CanvasPosition=Vector2.zero
end
bind(query:GetPropertyChangedSignal("Text"),search)
local c=pages.Clues
text(c,"Manually label a reference image asset in your own practice dataset.",0,0,446,36,13,C.muted)
local asset=field(c,"Numeric asset ID or rbxassetid://...",0,43,446,33)
local answer=field(c,"Anime title or alias",0,85,446,33)
local cout,cs=results(c,167,181)
local function lookupAsset()
 local n=id(asset.Text)
 if not n then cout.Text="Enter a valid numeric asset ID.";return end
 local a=memory[n];cout.Text=a and ("Saved match: "..a.."\nSource: your manually labeled reference.") or "Unknown asset. No visual recognition model is installed."
end
button(c,"Lookup ID",0,126,141,31,lookupAsset)
button(c,"Save match",150,126,142,31,function()
 local n=id(asset.Text);local a=exactTitle(answer.Text)
 if not n or not a then cout.Text="Enter an ID and a title from the database.";return end
 memory[n]=a.title;cout.Text="Saved: "..n.." -> "..a.title.."\nSession memory only."
end)
button(c,"Remove",301,126,145,31,function() local n=id(asset.Text);if n then memory[n]=nil end;cout.Text="Removed matching entry if present." end)
cout.Text="No verified asset IDs were available from screenshots. Add your own labeled references."
-- Watch only a user-selected on-screen region in an authorized practice UI.
-- A label is never invented from an unknown asset. Crop data distinguishes sprites.
-- Automatic visible-clue recognition in a permitted practice environment.
-- Uses public asset metadata, not pixel inference. Does not inspect hidden clues or submit answers.
local Marketplace=game:GetService("MarketplaceService")
local labels=type(env.AnimeHubLabelsV2)=="table" and env.AnimeHubLabelsV2 or {}
env.AnimeHubLabelsV2=labels
local auto=pages.Auto
local watching=true
local found={}
local selected=1
local signature=""
local cache={}
local pending={}
local queue={}
local queued={}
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
   if not a.Visible then return nil end
   if a.ClipsDescendants then
    local p,z=a.AbsolutePosition,a.AbsoluteSize
    x1=math.max(x1,p.X);y1=math.max(y1,p.Y);x2=math.min(x2,p.X+z.X);y2=math.min(y2,p.Y+z.Y)
   end
  elseif a:IsA("CanvasGroup") and a.GroupTransparency>=.99 then return nil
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
-- Whole-word matching reduces misleading hits on generic filenames.
local generic={}
for word in ("anime image images asset decal picture portrait character characters hard medium easy extreme icon thumbnail background screenshot frame card art render wallpaper texture render png jpg jpeg webp test default copy edit new title name girl boy man woman face eyes power shadow light dark happy king queen rock mob ray nine twelve nine ten one two zero nine"):gmatch("%S+") do generic[word]=true end
local function words(s)
 return tostring(s or ""):gsub("([a-z])([A-Z])","%1 %2"):lower():gsub("é","e"):gsub("×","x"):gsub("[^%w]+"," "):gsub("^%s+",""):gsub("%s+$","")
end
local function matchesName(hay,needle)
 local n=words(needle)
 if #n<4 or generic[n] or n:match("^%d+$") then return false end
 if hay==n then return true end
 if #n>=5 and (" "..hay.." "):find(" "..n.." ",1,true) then return true end
 return false
end
local function infer(raw)
 local hay=words(raw)
 local matches={}
 if hay=="" then return matches end
 for _,a in ipairs(db) do
  local best,character=0,nil
  for _,n in ipairs(a.characters) do
   if matchesName(hay,n) then
    local nword=words(n)
    local points=nword:find(" ",1,true) and 8 or 5
    if points>best then best=points;character=n end
   end
  end
  local explicit=matchesName(hay,a.title)
  for _,alias in ipairs(a.aliases) do if #words(alias)>=5 and matchesName(hay,alias) then explicit=true end end
  if explicit then best+=10 end
  if best>0 then matches[#matches+1]={anime=a.title,character=character,score=best,source="Public asset name"} end
 end
 table.sort(matches,function(a,b) if a.score~=b.score then return a.score>b.score end;return a.anime<b.anime end)
 return matches
end
local function queueAsset(n)
 if not n or queued[n] or pending[n] then return end
 local entry=cache[n]
 if entry and (entry.ok or os.clock()-entry.at<60) then return end
 if #queue>=20 then return end
 queue[#queue+1]=n;queued[n]=true
end
task.spawn(function()
 while alive do
  local n=table.remove(queue,1)
  if n then
   queued[n]=nil
   pending[n]=true
   local ok,info=pcall(function() return Marketplace:GetProductInfoAsync(tonumber(n),Enum.InfoType.Asset) end)
   if not ok then
    -- Older Roblox runtime fallback; ordinary documented API only.
    ok,info=pcall(function() return Marketplace:GetProductInfo(tonumber(n),Enum.InfoType.Asset) end)
   end
   local assetName=ok and type(info)=="table" and tostring(info.Name or "") or ""
   cache[n]={ok=assetName~="",at=os.clock(),name=assetName,matches=infer(assetName)}
   pending[n]=nil
   task.wait(.55)
  else task.wait(.2) end
 end
end)
local result=text(auto,"Waiting for a visible practice question...",0,84,446,66,16,C.white)
text(auto,"AUTO DETECTION  /  character cards only\nStarts automatically; no area selection required.",0,0,446,40,12,C.muted)
local monitorBtn
local preview=new("ImageLabel",auto,{Position=UDim2.fromOffset(0,154),Size=UDim2.fromOffset(102,120),BackgroundColor3=C.panel,Image="",ScaleType=Enum.ScaleType.Fit,BorderSizePixel=0})
stroke(preview)
local detail=text(auto,"",112,154,334,120,12,C.muted)
local extra=text(auto,"Recognizes descriptive asset names, not image pixels.",0,280,446,68,12,C.muted)
local function candidates(f)
 local label=labels[f.key]
 if label and label.anime then return {{anime=label.anime,character=label.character,score=30,source="Saved reference"}} end
 if type(memory[f.key])=="string" then return {{anime=memory[f.key],score=25,source="Saved reference"}} end
 local e=f.assetId and cache[f.assetId]
 return e and e.matches or {}
end
local function update()
 local votes={}
 for _,f in ipairs(found) do
  local c=candidates(f)
  -- Only the most credible candidates from each image contribute.
  local top=c[1] and c[1].score or 0
  for _,m in ipairs(c) do
   if m.score==top then
    local v=votes[m.anime] or {anime=m.anime,score=0,clues=0}
    v.score+=m.score;v.clues+=1;votes[m.anime]=v
   end
  end
 end
 local sorted={}
 for _,v in pairs(votes) do sorted[#sorted+1]=v end
 table.sort(sorted,function(a,b) if a.clues~=b.clues then return a.clues>b.clues end;if a.score~=b.score then return a.score>b.score end;return a.anime<b.anime end)
 local f=found[selected]
 if not f then
  preview.Image="";detail.Text=""
  result.Text=watching and "Waiting for a visible practice question..." or "Watcher paused."
  extra.Text="Clues will be detected automatically when the question appears."
  return
 end
 preview.Image=f.image;preview.ImageRectOffset=f.offset;preview.ImageRectSize=f.size
 local c=candidates(f);local e=f.assetId and cache[f.assetId]
 if c[1] then
  local n=c[1]
  local tied=c[2] and c[2].score==n.score
  detail.Text=("Image %d/%d\n"):format(selected,#found)..(n.character or "Character unknown").."\n"..(tied and "Multiple possible anime" or n.anime).."\n"..n.source
 elseif e and e.ok then
  detail.Text=("Image %d/%d\nAsset name: %s\nNo reliable name match"):format(selected,#found,e.name)
 elseif e then
  detail.Text=("Image %d/%d\nPublic metadata unavailable"):format(selected,#found)
 else
  detail.Text=("Image %d/%d\n%s"):format(selected,#found,f.assetId and "Checking public asset name..." or "No supported asset ID")
 end
 if sorted[1] then
  local a,b=sorted[1],sorted[2]
  local ambiguous=b and a.clues==b.clues and a.score==b.score
  result.Text=(ambiguous and "Possible anime:\n" or "Suggested anime:\n")..a.anime..(ambiguous and (" / "..b.anime) or "")
  local alts={}
  for i=2,math.min(3,#sorted) do alts[#alts+1]=sorted[i].anime end
  extra.Text=("Matched %d/%d visible clues."):format(a.clues,#found)..(#alts>0 and ("\nOther: "..table.concat(alts," / ")) or "").."\nName-based suggestion; verify before answering."
 else
  result.Text="Unknown anime — "..#found.." visible clue(s)"
  extra.Text="No reliable title or character name in available metadata. A visual model or labeled reference is needed."
 end
end
monitorBtn=button(auto,"Pause watcher",0,45,143,31,function()
 watching=not watching;monitorBtn.Text=watching and "Pause watcher" or "Resume watcher"
 if not watching then found={};selected=1;signature="";update() end
end)
button(auto,"Next image",151,45,143,31,function()
 if #found>0 then selected=selected%#found+1;update() end
end)
button(auto,"Refresh",302,45,144,31,function()
 signature="";for k,e in pairs(cache) do if not e.ok then cache[k]=nil end end
end)
local function scan()
 local v=viewport()
 local all=parent:GetDescendants()
 local answer=nil
 local isCharacters=false
 -- The screenshots show the answer field just below the four clue cards.
 -- Use the actual visible answer field if possible, not mouse calibration.
 for _,o in ipairs(all) do
  if o:IsA("TextBox") then
   local ph=words(o.PlaceholderText)
   if ph:find("type the anime",1,true) and visibleRect(o) then answer=o end
  elseif o:IsA("TextLabel") or o:IsA("TextButton") then
   if words(o.Text)=="characters" and visibleRect(o) then isCharacters=true end
  end
 end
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
      if k then nextFound[#nextFound+1]={key=k,assetId=n,image=o.Image,offset=o.ImageRectOffset,size=o.ImageRectSize,x=x,y=y,area=w*h} end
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
 local keys={}
 for _,f in ipairs(unique) do keys[#keys+1]=f.key;queueAsset(f.assetId) end
 local sig=table.concat(keys,"|")
 if sig~=signature then signature=sig;selected=1 end
 found=unique
 selected=math.max(1,math.min(selected,#found))
 update()
 if not answer then status.Text="AUTO | waiting for the anime answer box"
 elseif #found==0 then status.Text="AUTO | answer box detected; waiting for clue cards"
 else status.Text=("AUTO | %d clue(s) | %s"):format(#found,isCharacters and "Characters" or "visible cards") end
end
task.spawn(function()
 while alive do
  if watching then
   local ok,err=pcall(scan)
   if not ok then status.Text="Watcher: "..tostring(err):sub(1,105) end
  end
  task.wait(.40)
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
text(settings,#db.." candidate titles\n"..characterCount.." character-name entries across "..castCount.." titles\nNot the verified Roblox question list.",0,0,446,75,14)
local keyBtn
keyBtn=button(settings,"Menu key: RightShift",0,84,446,33,function() rebinding=true;keyBtn.Text="Press a key (Esc cancels)" end)
button(settings,"Restore default shortcut",0,126,446,33,function() key=Enum.KeyCode.RightShift;rebinding=false;keyBtn.Text="Menu key: "..key.Name end)
text(settings,"Lookup: enter multiple clues separated by commas.\nClues: exact matches only, manually supplied IDs.\nPractice: independent character-name quiz.\nAuto: detects visible portrait cards and checks public asset names. No pixel recognition or answer submission.",0,171,446,147,13,C.muted)
bind(UIS.InputBegan,function(i)
 if i.UserInputType~=Enum.UserInputType.Keyboard or UIS:GetFocusedTextBox() then return end
 if rebinding then if i.KeyCode~=Enum.KeyCode.Escape and i.KeyCode~=Enum.KeyCode.Unknown then key=i.KeyCode end;rebinding=false;keyBtn.Text="Menu key: "..key.Name;return end
 if i.KeyCode==key then open(not frame.Visible) end
end)
gui.Destroying:Connect(function() alive=false;for _,v in ipairs(con) do v:Disconnect() end;table.clear(con) end)
search();advance();show("Auto")
status.Text=#db.." titles | "..characterCount.." name entries | automatic watcher"
