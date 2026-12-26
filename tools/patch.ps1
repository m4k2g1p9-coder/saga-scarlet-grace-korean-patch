param([Parameter(Mandatory=$true)][ValidateSet('Check','Install','Restore')]$Mode,[Parameter(Mandatory=$true)][string]$GameDir)
$ErrorActionPreference='Stop'
$GameDir=(Resolve-Path -LiteralPath $GameDir).Path
$base=Join-Path $GameDir 'SaGaSCARLETGRACE_Data'
$movie='OP_SaGaSCARLETGRACE.mp4'
$backup=Join-Path $GameDir '_ko_patch_backup\SSG_JP'
$manifest=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'files.json') -Encoding UTF8 -Raw | ConvertFrom-Json
if(@($manifest | Where-Object {$_.path -ceq $movie}).Count -ne 1 -or !(Test-Path -LiteralPath "$GameDir\SaGaSCARLETGRACE.exe" -PathType Leaf)){throw '게임 폴더 또는 설치 파일을 확인하세요.'}
if($Mode -ne 'Check' -and (Get-Process -Name SaGaSCARLETGRACE -ErrorAction SilentlyContinue)){throw '게임을 종료한 뒤 다시 시도하세요.'}
function FileDigest($p){(Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash}
$jobs=@()
$original=0
# f·g의 서명 교체본만 복원한다. h의 설치 대상 수와 백업에는 추가하지 않는다.
$signaturePath='StreamingAssets\Bundles\EventRes\event_data_a000_bm000_00.unity3d'
$signatureOriginal='c9f51419bdfd61da6f692a3af63d3d5cf2b38d760626847d0e9e740481b70d17'
$signatureOld='c7652d380fab3254982e865f403ddbd49535c7a5352e34296c619860e2e886b0'
if($manifest.Count -ne 223 -or $manifest.path -contains $signaturePath){throw 'files.json을 확인하세요.'}
$signature=Join-Path $base $signaturePath
$savedSignature=Join-Path $backup $signaturePath
if(Test-Path -LiteralPath $signature -PathType Leaf){
 $current=FileDigest $signature
 if($current -eq $signatureOriginal){
  Write-Output '작곡가 서명 원본'
 }elseif($current -eq $signatureOld){
  if(!(Test-Path -LiteralPath $savedSignature -PathType Leaf) -or (FileDigest $savedSignature) -ne $signatureOriginal){
   throw "작곡가 서명의 원본 백업이 없거나 다릅니다. $savedSignature"
  }
  Write-Output '작곡가 서명 이전 한글판 (설치 또는 원상복구 시 원본으로 복원)'
  if($Mode -ne 'Check'){
   $jobs+=@{p=$signature;b=$savedSignature;hash=$current;m=@{before=$signatureOriginal};restore=$true}
  }
 }else{throw "지원하지 않는 작곡가 서명 파일입니다. Steam 일본어판을 확인하세요. $signature"}
}else{
 throw "작곡가 서명 파일이 없습니다. $signature"
}
# e·h·i에서 바뀐 파일은 해당 버전의 해시와 일본어 원본 백업이 모두 맞을 때만 갱신한다.
$previous=@{
 'StreamingAssets\Bundles\Menu\menu_bundle_uld_newworldhud_ps4.unity3d'=@('c1c4467dce0b954bd8629d4827b742a43611df2d06e02cd7c7d4bcf9b3720d63')
 'StreamingAssets\Bundles\Menu\menu_bundle_uld_newtown_ps4.unity3d'=@('537cb7788ddc0acc87e2db65716d8624471fcad101d8599e4200b8666078daf5')
 'StreamingAssets\Bundles\Menu\menu_bundle_uld_newformation_mobile.unity3d'=@('0d66687e96c4fc67974432e2a42fd9d25e8632834d95c95217699429a84248c5')
 'StreamingAssets\Bundles\Menu\menu_bundle_uld_newbattlefluxreward_ps4.unity3d'=@('5e9c86cae629848e900cfa4eb847a4833ed10f57ffb5723ff8b67c9672cc158f')
 'StreamingAssets\Bundles\Menu\menu_bundle_uld_newbattlefluxreward_mobile.unity3d'=@('eabda627b26f36cd78e62da0ead2c7e2c491093e95a5b4d9d537a231219411b0')
 'StreamingAssets\Bundles\Menu\menu_bundle_uld_newagency_mobile.unity3d'=@('cc2e02644e5facb4fb8a5db40653f8891fd11116c280772bcb4a922db83d40bd')
 'StreamingAssets\Bundles\EventRes\event_data_401.unity3d'=@('1ff405a3884f4f0d7a316ecd206772cf91e0c5a675c6af05a770ead5b566b893')
 'StreamingAssets\Bundles\EventRes\event_data_016.unity3d'=@('7cc4f3801593092ae75e48706995f464aa16b7e0ea756ee1a40b99da5cc44b59')
 'StreamingAssets\Bundles\Menu\menu_bundle_tips_tips_m_030.unity3d'=@('21f3a9cb3b45032324b769bdb4e9d4ee1a99f72034fa82e54500b9bc95a25677')
 'StreamingAssets\Bundles\Menu\menu_bundle_tips_tips_030.unity3d'=@('797fb5ebbed165a5ffd36c6d1f09717a555a4112050b46b140f2e7746ee83983')
 'StreamingAssets\Bundles\System\eventtexttable_area012.unity3d'=@('2f60392d3c32dc5f71eddb4f25cc38764e74e0915d8119b364e6547a1dd4cf69')
 'StreamingAssets\Bundles\System\cseventtexttable_area021.bytes'=@('a388b428da0d6d2b68c361a749c43101c6a9d60f6a199df8c057e67a33fdfec7')
 'StreamingAssets\Bundles\EventRes\event_data_102.unity3d'=@('fa14a361d7470fb165e4cd1a1d4ed9e2cf5d58d74f613f10f46f755dd6c915f2')
 'StreamingAssets\Bundles\EventRes\event_data_101.unity3d'=@('335c91cbeab09394ac72fb5af11f7653f5ffbcb9f05767bae8ea8e8a7058dc86')
 'StreamingAssets\Bundles\EventRes\event_data_010.unity3d'=@('32d4b6a00049a0ef99fd52a16e5ea2ec4bcccdeb45ee723ae5c6ef63b7458c5b','d9e828a9097d3314981ebc657d143e7ce498e7ed126d92a8f237160c4ae5d415')
 'StreamingAssets\Bundles\EventRes\event_data_007.unity3d'=@('1524ece207cbce3228a3ba19236e6b18ffa1785342fe6da0ffbb60f82906c845')
 'StreamingAssets\Bundles\EventRes\event_data_006.unity3d'=@('b1ab5d3e5a13cbfe86c4fbfac11e37998b4e6844c5c950e50d89c86b194ded38')
 'StreamingAssets\Bundles\Menu\menu_bundle_tips_tips_m_012.unity3d'=@('88857253af58b7640966acc41c0346a8a7ccc3959e3edd8258ea6eafd9287b26')
 'StreamingAssets\Bundles\Menu\menu_bundle_tips_tips_m_011.unity3d'=@('5d93a6988c6bb9810a8f2f827d174179ea4d1dda8d07928d40a831a682eac86c','394c715bbd781096f9bddc5301ad4424f0222eb2d48a3b718d24dff6cb916197')
 'StreamingAssets\Bundles\Menu\menu_bundle_tips_tips_m_001.unity3d'=@('e37688e7195afa7ded33b72b26bfeafee187c4505fc781d801b9b441a0fb136b','38b4993ee199126f38ef74dfb5733f629afa2244123fa66a91ab55f61c7a71b3')
 'StreamingAssets\Bundles\Menu\menu_bundle_tips_tips_012.unity3d'=@('d300f676e129c85962d2e749e09b674c9d5428ab393b2abf2dba83c3ebc778e1')
 'StreamingAssets\Bundles\Menu\menu_bundle_tips_tips_008.unity3d'=@('80e8ce4a4cc94638e86129abd35a4df81fe6f74c6d2d308caa08f1c29d331524','415f572bc33cf933aa471a2ec19162edadf3fbb206b513d730f4e6a9b123fee1')
 'StreamingAssets\Bundles\System\eventtexttable_area021.unity3d'=@('44d67403d354571313f10500ad0003707a2b04f82008b2e6713b293d5eca7b60')
 'StreamingAssets\Bundles\System\eventtexttable_area020.unity3d'=@('c8b13c3ecd01b9f4cb62218a9f5fe770fd6bdaec872073b9ce94c449fbba34e6')
 'StreamingAssets\Bundles\System\eventtexttable_area019.unity3d'=@('b5c9f3a85b813ac2a94a4a43f0f2a106ad75a67c50685337137168ab87bab49b')
 'StreamingAssets\Bundles\System\eventtexttable_area018.unity3d'=@('db0a3505d1d4a521019fa961368c0cbbfb46c1d041814c4d834706d90ea5c712')
 'StreamingAssets\Bundles\System\eventtexttable_area017.unity3d'=@('0f36652cf615edc57ffa973c70bfa279ac813ebed9ec88fe9023ce6bb479a803')
 'StreamingAssets\Bundles\System\eventtexttable_area016.unity3d'=@('4f0c3a7a3168ce77363d45793101d7c5deac47ac0cd35fa5f3a56e00037bdfcc','923019ba99459867a04d8f0a39d05cf71e1e92d5841a6fe18ba53bbf82c46290')
 'StreamingAssets\Bundles\System\eventtexttable_area014.unity3d'=@('17809ca4597dc464a3502c70fd1d7cc3a5d451d6a23de1868bf717563e8792c0','38a37b59798b5960a29ba2c62d891a8ca53bdd798216190c7cf3fffe5d5cd1c1')
 'StreamingAssets\Bundles\System\eventtexttable_area013.unity3d'=@('e3bf57795240f43e2957f7ec45f0b023c88b0fbbefce91f69087158abefe29ee','1a75bd4ed44793349aa267b570e8417a2be9d2553bb41d68b24ab96cfe2a049a')
 'StreamingAssets\Bundles\System\eventtexttable_area009.unity3d'=@('912f9dc6860b46cb34b4801b8d4275c37f9836522d3efeb96689e504f0990db2','b094e73d0a1fd8f73e2424712ec96a6962236b2f8bd398bf9f1336359ded0e0c')
 'StreamingAssets\Bundles\System\eventtexttable_area008.unity3d'=@('578c0accee2d2963cf5c7a7f19135300f86b61a1993c8424b87ba59327464d96','a8675ec2166beec685205369e2f2ee3fe318408cc33f2b626b525b3f52242702')
 'StreamingAssets\Bundles\System\eventtexttable_area007.unity3d'=@('4b269c1d3dd3c8b7aabc88ddde8cee0ff0a19ca80680add894cdfe140bc962ef','60001f55afdcbb48182a97f35b82e0ff62644e61f0c0a494699dbb6e787072f6')
 'StreamingAssets\Bundles\System\eventtexttable_area006.unity3d'=@('08c73394b63c6789c64db4c466fd108ed9c382d40551299251dc427fe9457449','245df728ed5ee1b127ecc07c944ba45706ff821808b5cb7494e3219bdf0acc6e')
 'StreamingAssets\Bundles\System\eventtexttable_area005.unity3d'=@('20b3e1d410bcacf5452b32084d98bb11b33b4e64ff0779113adc8a1de8b4eecc','af38041eed6f2fec05355d267158260668da3710cf99acdc63f2d6043ec8cbec')
 'StreamingAssets\Bundles\System\eventtexttable_area004.unity3d'=@('fee8239f5910f502065ad54b66c588babfcb6dcc08349a24e62789adae679aba','bd314c3f4980360bff6844d5407f6ec4ecc915cde327500dad60da72e3bf64a3')
 'StreamingAssets\Bundles\System\eventtexttable_area003.unity3d'=@('cf662ab099e04fa6697bc8beac694e65ec47236802b442df0cccd67ccfce3421','a527f07b41d109802ac907ca7b78261e4c70c659d0d09b91ea3907ebc9b0d334')
 'StreamingAssets\Bundles\System\eventtexttable_area002.unity3d'=@('feb77d9ee54f06064ad2d845ce19a668c14981b8294bb65297138235cf3349b3','e63bc1745a3023d598867c6a57a6fd9253ceb7c2fd5ffc9f7ae05312b4697357')
 'StreamingAssets\Bundles\System\cseventtexttable_area019.bytes'=@('e38c8bf80d50116ddc5168e619049456bfda0ee9ff76fa14ff53323e5bb043d2','d9675f6c9cb25366e2b2c844f49503ff69f561580893f28a3673fbf366c36edc')
 'StreamingAssets\Bundles\System\cseventtexttable_area016.bytes'=@('bfd61e203b3d31b4cf3eecf37847ddc5918158cd3cf4550b248eeda19a908cbf','df0d620c3124e04b8371121e4e4ae3029c29cb4cbfe32cba61022a523b402bc1')
 'StreamingAssets\Bundles\System\cseventtexttable_area008.bytes'=@('2286ff0ed67d4f290815961e44ea5df2450086f252fc0d79496082fc5df4dcd5','42e572577142655e91e82f914a313ea8c3c62b380f0197d3150ee792fda9a761')
 'StreamingAssets\Bundles\System\cseventtexttable_area006.bytes'=@('247d45a2824d24001bc7f777c0c6a386cdcf2b6c16efe80bcb161b7b583ca736','e3b1a46303c6864b4ed4a7fd40049e031832ca7015bca04daa0c6a3946d69583')
 'StreamingAssets\Bundles\System\cseventtexttable_area003.bytes'=@('2c245a4439df19128a296d6dfa82e404645ec3e168790bf746ba45b47ea00d97','44c2189dcebcae11e9c7b8af36d88fdebb89ad9ac76d40fde3003ccdf4014c7a')
 'StreamingAssets\Bundles\Menu\menu_bundle_uld_newtown_mobile.unity3d'=@('28d44a223f27a37d9928fecb7521791dbbf3119d816ab74609d412404453ab63','8d2e77be31b98b3d7cd5e878446288ae937a0470ca6a9f6c2d023e216239f023')
 'StreamingAssets\Bundles\Menu\menu_bundle_uld_newtitle_ps4.unity3d'=@('c86e43c41ed3ca073342be1ed5de49ef850907c49a56dccb37aa7b18f1681e4d')
 'StreamingAssets\Bundles\Menu\menu_bundle_uld_newformation_ps4.unity3d'=@('de58056bc637129c8ad33f63726f3c19eaadbd1d8ceae5c32e8572a09fb0237c','e76eff9cd6e4971cfa2df496060e9bc44f34ddb46cac033c2edaa640122844c6')
 'StreamingAssets\Bundles\Menu\menu_bundle_uld_newcharaselect_ps4.unity3d'=@('995810e1b9049a22754b563d11c9d24686d298130462f13337fdc10adfb31f9b')
 'StreamingAssets\Bundles\Menu\menu_bundle_uld_newcharaselect_mobile.unity3d'=@('b8c8ce826a98d0b78880810d6255d3875d6c32c4988abca48dc654f42dbbb85b')
 'StreamingAssets\Bundles\Menu\menu_bundle_uld_newbattle_mobile.unity3d'=@('7c1b597b0f436629f47476bebaa27fca00b9f6281f532408a316bef752a1d5bb')
 'StreamingAssets\Bundles\Menu\menu_bundle_resident_ps4.unity3d'=@('f19043e59eaa7f6e66bd61d0ddf8b27a6ca93b0899991bcc3c7255baa1c17397')
 'StreamingAssets\Bundles\Menu\menu_bundle_resident_mobile.unity3d'=@('b39940d5bc6f7b577f7aee50534cb627bf4f0328938ee124d6c2b564d5e1c826')
 'Managed\Assembly-CSharp.dll'=@('18c3773fcd6276e3bc3bf0439ed76fed74cdd8cd53e7e58d8440a82e1604dca0')
 'StreamingAssets\Bundles\System\cseventtexttable_area014.bytes'=@('e2d63906a80ed263d832ab8acf6b8d43e6af23cf0b0e00d3fc528be686e6b171','031fc033345e5fac811401d1982ace60d8307dbc901257bace6e6af4bc6c043f','c77d4e252d23afc4adb6ceb8d87ecc60d78cd17b3edfb391aa2af19c95524d3c')
 'StreamingAssets\Bundles\System\plan.unity3d'=@('b56832eaa81636eff6a05d191641ee832d15dd9e2bf19ddeb1ec907a87e0aa48','a7fab5de2cb353a3c22ed34223b5f1e0ebe1f58eb27b2e7282483e6a202aea67','2357dc44fce7d546c5679158a101763e3cf41c1478a6e1cf805108ed3460a76e','7add49cbf116b15374c8edbf801e2f84fb399451bd5312e0057ec25300a8f95a','63cbefe5090d2a1f8bb677c4ed2b64b8e2a233e99504861c1aa7e4731deb0e1f','35f65e3644ae16e4faa929ff95ec6845524d4b4bab070e5c5aff090b6b75fdf3')
 'StreamingAssets\Bundles\System\cseventtexttable_area005.bytes'=@('4ecd604b2498e9f9db5d376066a2677e1e0d80f30dd118966bd45ac606ff8a2f','54579c67b138e3a4d8de479ad9e4d86e15d720c4c513b851c53d95eaa32d9e5f','e8b28aabb783294c7a7bbf85ef920ef5516098f8af8a457235cb4fe744648429')
 'StreamingAssets\Bundles\Menu\menu_bundle_font.unity3d'=@('2357d9b390cb2c6e8843c01e42d0e3e67b38c96abc06c6655f3bf290d9ffe0ac','35ad581e7d06ba8974cebd1e4c4bb469d72627e6d1ef500d4c17ced2133b2102','ed1563fe9b6ab82fd516b0688f50543d354072340ae2aacc2342d9d1d3648962')
 'StreamingAssets\Bundles\Menu\menu_bundle_font_1k.unity3d'=@('7c99b24c1fa3f0105eb65bfa46eece8db8f85d7443d6406a1b78af5eb3771d7d','d537c012130c02a88d62284ad8f154e39bc80868c75e1c65d5d80337320a277e','b95d0e5c90f10512720192f388033b86090a5c11e10183175ede49df899f7253')
 'StreamingAssets\Bundles\Menu\menu_bundle_font_2k.unity3d'=@('7cb18737a60a38408d69e2ac1da1c874fb34615c7b3af700d1efa38db12e1f0a','cb54f1bf29865570b53fd7e8a0f8670fa80312e4f878f6bb00cda587435a05c4','4dcbe51e9f8da075bf1b334053fe2738184175aac6610ab21ca99c99faccea1a')
 'StreamingAssets\Bundles\System\cseventtexttable_area001.bytes'=@('23554b5f7d9e3281bb868469fb1e8f99436cd09852b89a34088c143f06994c4f','5ad4c7274dc1d291b8360756d2fe97601f931b57a46e35dfe7703c2a63b071ac','d5b3d23dabca0db4ba967d9b8fdc1b7b0cc050ea7c113431c2c703285f6fb65b')
 'StreamingAssets\Bundles\System\cseventtexttable_area002.bytes'=@('1a135ecdb5515677e8d39b0efbec1e22e47e66f35fa9840828210aad8e4726da','bca4c8dd8ecbdce80fd02103193cf2cf7e1b4676c2a523b10403956be80a1ece','9142e7c92a7f16d285ec6e1b9f0a7062566a438055f63dd310decfeefc0779cd')
 'StreamingAssets\Bundles\System\cseventtexttable_area004.bytes'=@('731574a4886bccc56e65e4f3d691a5474d08f989ea0f15ef03c1be8a7aeb3b4b','147803b51f330a35d2576f2bb84077d379b955b0b530112f38baad4169a75ba8','3ffcb4261a25f0a8d5abd161afd78802a3b8e8be0ca69e1111913383f799b2e7')
 'StreamingAssets\Bundles\System\cseventtexttable_area007.bytes'=@('c9d3e47ac33cafc57e01b2442ae6074c2ca8918fce43f48ce3f01dd047d44bdb','b198ded9d15c0e42fdae34238c202ca69a4829bebd7e9869f0a8464b5ffce7ba','f093f35e5355c1a93faecf3b9594b9ccbfe460f2158f068e11e892c5ccecc046')
 'StreamingAssets\Bundles\System\cseventtexttable_area009.bytes'=@('66749838d92eedbc45f00a2f7aa8ca9f9e065c632b24676e9cc7eb3f1f3e3cf8','dad2838a68548fc8dc7b51fa416c0ac20018c16046a8ef51335c320eb62412dc','7a861f7f117d29bc22af83dc3bf9f4ec7886cdef41959d47b335832a180b0e23')
 'StreamingAssets\Bundles\System\cseventtexttable_area010.bytes'=@('6c1075dda8b0fe0cf78dbb6411e34b8a2fd52b28811ea2778d58fa879b988c79','7a013338616b2b3162a9029ac4ebd6e3f08a7de4a74eaf4293625e5e6c58fa61','fb497b87da492fe5f8240145c0e0bce75b2db75235b1f047f5cb4ae8d65192cb')
 'StreamingAssets\Bundles\System\cseventtexttable_area011.bytes'=@('695a31e335ecfa0b9dce6d0319de91f92b3dcb688143e3339d824e533d256254','d73ed252dcb5c728e9ad9e3dd198c68a61eaf8ff54dd5fe7796bdcd3c971420e','fe2db754ad0389f5a6ab1287b9e5992be77fb1b66f29aa0068f15d17ef08b6b7')
 'StreamingAssets\Bundles\System\cseventtexttable_area012.bytes'=@('2a729332937c4bc67fa753b4508c4de3133302a709145ad39c16c3c7e2903623','70d053604f38019508da31630331ea87c1f54d2fadc6dc89984c97155295a8f8','968cc332951c58e258f36547443275bc3ad325e141ef6d29aab170a302b983d2')
 'StreamingAssets\Bundles\System\cseventtexttable_area013.bytes'=@('949ec6310022aeb4c715711be537aa3579bfd6670662ca7e90b4ace7fece4fb4','c01de067e25200442cc645a17a6597a6f9f28b4a58bcaf5a32600ffe46c763db','c904a25f72f9f7bbb2735dd4bfe96f16b6c091e6b5ccd549253d226602a467ed')
 'StreamingAssets\Bundles\System\cseventtexttable_area015.bytes'=@('3c6eda1b67f0c6fa51aeb58133a326d08cacd1c5c400e645c3d04d6c30f8eeda','bde49b2a69b24de75471570cfa16c5d54aed29825e6287b86a2991b3a3843fa1','f60d3f1b7b3269ba71a50ae4d3396dabf1256aab7a0bd2028699f3f2a3f705c3')
 'StreamingAssets\Bundles\System\cseventtexttable_area017.bytes'=@('a04ea62bde8505def56428acf216f71ab819bfed8457a899b31040b84a9a32e5','48aa3bef18a99ace0e07d172d6e96b1004f186039377e35f93494a09e2c7596d','ce3233bd06fcc0d6f5aee511724cbd1a47e0682d80d8004ec6393cfa89ae634a')
 'StreamingAssets\Bundles\System\cseventtexttable_area018.bytes'=@('6f29765875149aac4208dd18ba708535a3b096f4c0c7fb0a25cb188b1fa4972c','9cd0e6e3e64fdd553d55c1664512bed7b203396e4d5dc9c08e30ea5c4cec0fc2','f9fb73966dd21b05b31619a65ff747cc4ad4ca47c8c9f7e1a612d8f375b1aabe')
 'StreamingAssets\Bundles\System\cseventtexttable_area020.bytes'=@('9333146f2ba6534321a9e3a684550dcdb1f2933c83c45b3c5dd9b9e0145b9cbb','8b037d309ff2f19ea9875ee828aba8101647b72b67ea922d6f90a9cd0508a4f3')
 'StreamingAssets\Bundles\System\cseventtexttable_area022.bytes'=@('71e70d5f1b9ba484a623ff8bcc245285af5be3964b5b3ca3ceed3b95cfd08d5d','e2ab6b357131248e5432c8b2000b9645154026e82242130ab44a694826a920c3','60c9404a5636612689fd000207df978466940e5c1dd4b9242a6b806837857493')
 'StreamingAssets\Bundles\System\eventtexttable_area001.unity3d'=@('c332269007ee93e295e4a0cc7f7977918edf0c9f802008b1db430675696e20e3','63453433b9733786fc0b25315e0fa8d74f4a520337fc474dd84773a696525b2d','5aec84d67bf6de9855bdf664ce0fb63bf72f5da7aacb80f05138c7832887e459')
 'StreamingAssets\Bundles\System\eventtexttable_area010.unity3d'=@('bbf7a54f7af1b93c72a9d04c501c19e85a2d8dfe7abed8d7913ef33e6ece3f36','6c2db48365b936f4c736f876beedb0b6fc215a2583b74e5ef2c86f83c2da08e8','0e4234ddebcb9abc0d53448c5d43c947fedde1c506a8df7c355c0ac802dae566')
 'StreamingAssets\Bundles\System\eventtexttable_area011.unity3d'=@('18e9994054c82255824b57fe84ba05498cd9c63e18847b098e3705129f278f47','a1925c1b85a1517ede8ae47a8a9b4f761c724798841e0c40b583218d5527b2b1','c84aa25d0603ee0dd30d636ea91fcb84cee9276a3144035bb00eef0301309852')
 'StreamingAssets\Bundles\System\eventtexttable_area015.unity3d'=@('f0871f4b2c8f633bc6754728d6d1c611f3fecccb97c6721d860e36c377b4eb42','4ae8cf33765a82d998fb02d88984b47b23cef14f492fdab7c6c2fde2f16261c7','d447d504c14b3b7f45e7e5ed5ee37b57626ec57b0d64c10fcbf3ea58a3fb5f61')
 'StreamingAssets\Bundles\System\scenarioselectquestiontexttable.unity3d'=@('d3d0806c16d49d19b162df017d42aa72b2a4b26dc5e90073205e420951155fde','a6ea561f97ac2ea7fc743c55c6d47b5a2682bc82465bf473915a12dea646dc2c','c703177a4154958baaa8ea64e3ee7a0002ecfb7fc96747a110b971acaf09a0ee','c2aa91360feba87f4ba2d0d846e8cbc76858ebeb08f3099d6792535b75769b7e')
 'StreamingAssets\Bundles\System\staffrollcharatexttable.unity3d'=@('fc8937fe2138031bbc832866f8fe70a7fbf303b58eaf974baeb3e9ef35e5fc15','336784e3bc7aeda829c67a74a899380b4681ab153ea07188470c139452c70d97','5b497b10c225ee829f8b201f7a5596eb6bee978c34de4e9dc0634d19d3ed8d31')
 'StreamingAssets\Bundles\System\staffrollscrolltexttable.unity3d'=@('b26d1454321cdbca0064995b91aed5bd8c9766909c3291f231190962490f1c99','9b0a8ec157ff309ef182f60d279caa8655635136c02ceb2432a6fec80d553fc8')
 'StreamingAssets\Bundles\Menu\menu_bundle_staffroll.unity3d'=@('3451c8095d28c7cf52602c9b64c9823999add7fbe3a457378bfc27c0672328d8')
 'StreamingAssets\Bundles\Menu\menu_bundle_title_01.unity3d'=@('5fb6cce080a189752d1a6c6ce7c35e429a326e025127299869ece1eff36a51e7')
}
$older=0
foreach($m in $manifest){
 if($m.path -ceq $movie){
  if($m.format -cne 'xor-v1'){throw '지원하지 않는 영상 패치 형식입니다.'}
  $p=Join-Path $GameDir $movie
 }else{
  $icon=$m.path -cmatch '^StreamingAssets\\(save_icon_(Balmaint|Leonard|Taria|Urpina)_Clear|SaveIcon(Empty|Saved))\.png\z'
  if(!$icon -and $m.path -cne 'globalgamemanagers' -and $m.path -cne 'resources.assets.resS' -and $m.path -notmatch '^(Managed|StreamingAssets)\\[a-zA-Z0-9_\-\\]+\.(dll|bytes|unity3d)\z'){throw '경로 오류'}
  $p=Join-Path $base $m.path
 }
 $b=Join-Path $backup $m.path
 $hash=FileDigest $p
 if($hash -eq $m.before){$original++}elseif($hash -ne $m.after){
  if(!$previous.ContainsKey($m.path) -or $previous[$m.path] -notcontains $hash){throw "지원하지 않는 원본 또는 다른 모드입니다. Steam 일본어판을 확인하세요. $p"}
  if(!(Test-Path -LiteralPath $b -PathType Leaf) -or (FileDigest $b) -ne $m.before){throw "이전 설치의 원본 백업이 없거나 다릅니다. $b"}
  $older++
 }
 if($m.path -ceq $movie){if($hash -eq $m.before){Write-Output '오프닝 영상 원본'}else{Write-Output '오프닝 영상 한글판'}}
 if($Mode -eq 'Check' -or ($Mode -eq 'Install' -and $hash -eq $m.after) -or ($Mode -eq 'Restore' -and $hash -eq $m.before)){continue}
 if(Test-Path -LiteralPath $b){if((FileDigest $b) -ne $m.before){throw "백업 불일치 $b"}}elseif($Mode -eq 'Restore'){throw "원본 백업 없음 $b"}
 $jobs+=@{p=$p;b=$b;m=$m;hash=$hash;restore=($Mode -eq 'Restore')}
}
Write-Output "원본 $original / 한글판 $($manifest.Count-$original-$older)"
if($older){Write-Output "이전 한글판 $older"}
if(!$jobs.Count){return}
Add-Type -TypeDefinition @"
using System.IO;
using System.Runtime.InteropServices;
public static class SsgDelta {
 [DllImport("msdelta.dll", CharSet=CharSet.Unicode, SetLastError=true)]
 public static extern bool ApplyDeltaW(long flags,string source,string delta,string target);
 // 각 조각은 앞 조각에 이어서 원본과 XOR한다. 원본 끝을 지나면 처음부터 다시 읽는다.
 public static void ApplyMoviePart(string source, string delta, Stream target) {
  using (var original = File.OpenRead(source))
  using (var patch = File.OpenRead(delta)) {
   original.Position = target.Position % original.Length;
   var data = new byte[1048576];
   var mask = new byte[data.Length];
   int n;
   while ((n = patch.Read(data, 0, data.Length)) != 0) {
    int pos = 0;
    while (pos < n) {
     if (original.Position == original.Length) original.Position = 0;
     var read = original.Read(mask, pos, n - pos);
     if (read == 0) throw new EndOfStreamException();
     pos += read;
    }
    for (int i = 0; i < n; ++i) data[i] ^= mask[i];
    target.Write(data, 0, n);
   }
  }
 }
}
"@
$tmp=Join-Path $GameDir ('_ssg_'+[guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($tmp)
$done=@()
$clean=$true
try{
 foreach($j in $jobs){
  $new=Join-Path $tmp ([guid]::NewGuid().ToString('N'))
  $j.new=$new
  $j.old=$new+'.old'
  if(!$j.restore){
   [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($j.b))
   if(!(Test-Path -LiteralPath $j.b)){[IO.File]::Copy($j.p,$j.b)}
   if((FileDigest $j.b) -ne $j.m.before){throw '백업 검사 실패'}
   $stream=[IO.File]::Create($new)
   try{
    foreach($part in $j.m.parts){
     if($part.delta -notmatch '^\d{3}(_\d+)?\.delta$'){throw '조각 이름 오류'}
     $delta=Join-Path "$PSScriptRoot\patch" $part.delta
     if((FileDigest $delta) -ne $part.patch){throw "손상된 패치 조각 $delta"}
     if($j.m.path -ceq $movie){
      [SsgDelta]::ApplyMoviePart($j.b,$delta,$stream)
      continue
     }
     $chunk=$new+$part.delta
     if(![SsgDelta]::ApplyDeltaW(0,$j.b,$delta,$chunk)){throw "패치 조립 실패 $delta"}
     $inputFile=[IO.File]::OpenRead($chunk)
     try{$inputFile.CopyTo($stream)}finally{$inputFile.Dispose()}
     [IO.File]::Delete($chunk)
    }
   }finally{$stream.Dispose()}
   $j.target=$j.m.after
  }else{[IO.File]::Copy($j.b,$new);$j.target=$j.m.before}
  if((FileDigest $new) -ne $j.target){throw "결과 불일치 $($j.p)"}
 }
 foreach($j in $jobs){
  if((FileDigest $j.p) -ne $j.hash){throw "파일이 작업 도중 변경됐습니다. $($j.p)"}
  [IO.File]::Replace($j.new,$j.p,$j.old)
  $done+=$j
  if((FileDigest $j.p) -ne $j.target){throw "교체 검증 실패 $($j.p)"}
 }
 Write-Output "파일 $($done.Count)개 교체 및 검증 완료"
}catch{
 $err=$_
 foreach($j in $done){try{[IO.File]::Copy($j.old,$j.p,$true)}catch{$clean=$false;Write-Warning "수동 복구용 파일 보존 $($j.old)"}}
 throw $err
}finally{
 if($clean -and [IO.Path]::GetDirectoryName($tmp) -eq $GameDir -and [IO.Path]::GetFileName($tmp) -match '^_ssg_[a-f0-9]{32}$'){[IO.Directory]::Delete($tmp,$true)}
}
