$ErrorActionPreference='Stop'
$stars=$downloads=$commits=0
foreach($repo in 'shiguang-schedule-guet','classroomlive','gps-locator','tronclass_plus') {
    $data=gh api graphql -f 'query=query($name:String!){repository(owner:"FuckGuet",name:$name){stargazerCount defaultBranchRef{target{... on Commit{history{totalCount}}}}}}' -f "name=$repo" | ConvertFrom-Json
    $r=$data.data.repository
    if ($LASTEXITCODE -or !$r.defaultBranchRef.target.history.totalCount){throw "读取 $repo 失败"}
    $stars+=$r.stargazerCount
    $commits+=$r.defaultBranchRef.target.history.totalCount
    $values=gh api "repos/FuckGuet/$repo/releases?per_page=100" --paginate --jq '.[] | select(.draft==false) | .assets[].download_count'
    if ($LASTEXITCODE){throw '读取下载量失败'}
    foreach($n in $values){$downloads+=[long]$n}
}
$date=[datetime]::UtcNow.AddHours(8).ToString('yyyy-MM-dd')
$notes=@('桂电一定要有电','早八已收容，请勿重启','仓鼠轮值中，请勿投喂 Bug','今日宜提交，忌忘记保存')
$note=$notes | Get-Random
@"
<svg xmlns="http://www.w3.org/2000/svg" width="960" height="200" viewBox="0 0 960 200" font-family="monospace,sans-serif" fill="#f5f1e6">
<rect width="960" height="200" fill="#20231f"/><path d="M320 25V135M640 25V135" stroke="#757568"/>
<g font-size="24" fill="#ff784e"><text x="30" y="48">星标 / STARS</text><text x="350" y="48">下载 / ASSETS</text><text x="670" y="48">提交 / COMMITS</text></g>
<g font-size="62"><text x="30" y="119">$stars</text><text x="350" y="119">$downloads</text><text x="670" y="119">$commits</text></g>
<text x="30" y="177" font-size="20">$date　/　04 REPOS　 ·　$note</text><rect x="816" y="156" width="106" height="24" stroke="#aaa" fill="none"/><rect x="820" y="160" height="16" width="92" fill="#ff542e"><animate attributeName="width" values="12;92;12" dur="6s" repeatCount="indefinite"/></rect></svg>
"@ | Set-Content assets/stats.svg
