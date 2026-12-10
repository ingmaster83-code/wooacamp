# frozen_string_literal: true
# 우아캠핑: 캠핑 유형 × 지역 목록 페이지
require_relative 'cat_pages'

module WooaCatSite
  SIDO = {
    '서울특별시' => '서울', '부산광역시' => '부산', '대구광역시' => '대구', '인천광역시' => '인천', '광주광역시' => '광주',
    '대전광역시' => '대전', '울산광역시' => '울산', '세종특별자치시' => '세종', '경기도' => '경기', '강원특별자치도' => '강원',
    '강원도' => '강원', '충청북도' => '충북', '충청남도' => '충남', '전북특별자치도' => '전북', '전라북도' => '전북',
    '전라남도' => '전남', '경상북도' => '경북', '경상남도' => '경남', '제주특별자치도' => '제주', '제주도' => '제주'
  }.freeze

  # 조합 유형에서 같이 쓰는 판별식
  PET = ->(c) { c['animalCmgCl'].to_s.start_with?('가능') }
  GLAMP = ->(c) { c['induty'].to_s.include?('글램핑') }
  CARAVAN = ->(c) { c['induty'].to_s.include?('카라반') }
  AUTO = ->(c) { c['induty'].to_s.include?('자동차') }
  VALLEY = ->(c) { c['lctCl'].to_s.include?('계곡') }
  SEA = ->(c) { !(c['lctCl'].to_s =~ /해변|섬/).nil? }

  # 유형 => [slug, 표시명, 판별 람다]
  KINDS = {
    '캠핑장' => ['all', '캠핑장', ->(_) { true }],
    '글램핑' => ['glamping', '글램핑장', ->(c) { c['induty'].to_s.include?('글램핑') }],
    '카라반' => ['caravan', '카라반 캠핑장', ->(c) { c['induty'].to_s.include?('카라반') }],
    '오토' => ['auto', '오토캠핑장', ->(c) { c['induty'].to_s.include?('자동차') }],
    '반려' => ['pet', '애견동반 캠핑장', ->(c) { c['animalCmgCl'].to_s.start_with?('가능') }],
    '계곡' => ['valley', '계곡 캠핑장', ->(c) { c['lctCl'].to_s.include?('계곡') }],
    '바다' => ['sea', '바다 캠핑장', ->(c) { c['lctCl'].to_s =~ /해변|섬/ }],
    '숲' => ['forest', '숲속 캠핑장', ->(c) { c['lctCl'].to_s.include?('숲') }],
    '강호수' => ['river', '강·호수 캠핑장', ->(c) { c['lctCl'].to_s =~ /강|호수/ }],
    '아이' => ['kids', '아이랑 가기 좋은 캠핑장', ->(c) { "#{c['sbrsCl']},#{c['posblFcltyCl']}" =~ /놀이터|트렘폴린|어린이놀이/ }],
    '물놀이' => ['pool', '물놀이장 있는 캠핑장', ->(c) { "#{c['sbrsCl']},#{c['posblFcltyCl']}" =~ /물놀이장|수영장/ }],
    '낚시' => ['fishing', '낚시 가능한 캠핑장', ->(c) { c['posblFcltyCl'].to_s.include?('낚시') }],
    '겨울' => ['winter', '겨울 캠핑장', ->(c) { c['operPdCl'].to_s.include?('겨울') }],
    '반려글램핑' => ['pet-glamping', '애견동반 글램핑장', ->(c) { PET.call(c) && GLAMP.call(c) }],
    '반려카라반' => ['pet-caravan', '애견동반 카라반 캠핑장', ->(c) { PET.call(c) && CARAVAN.call(c) }],
    '반려오토' => ['pet-auto', '애견동반 오토캠핑장', ->(c) { PET.call(c) && AUTO.call(c) }],
    '반려계곡' => ['pet-valley', '애견동반 계곡 캠핑장', ->(c) { PET.call(c) && VALLEY.call(c) }],
    '반려바다' => ['pet-sea', '애견동반 바다 캠핑장', ->(c) { PET.call(c) && SEA.call(c) }],
    '계곡글램핑' => ['valley-glamping', '계곡 글램핑장', ->(c) { VALLEY.call(c) && GLAMP.call(c) }],
    '바다글램핑' => ['sea-glamping', '바다 글램핑장', ->(c) { SEA.call(c) && GLAMP.call(c) }],
    '계곡오토' => ['valley-auto', '계곡 오토캠핑장', ->(c) { VALLEY.call(c) && AUTO.call(c) }],
    '바다오토' => ['sea-auto', '바다 오토캠핑장', ->(c) { SEA.call(c) && AUTO.call(c) }],
    '산' => ['mountain', '산 캠핑장', ->(c) { c['lctCl'].to_s.split(',').include?('산') }],
    '단풍' => ['autumn', '가을 단풍 캠핑장', ->(c) { c['themaEnvrnCl'].to_s.include?('가을단풍') }],
    '봄꽃' => ['spring', '봄꽃 캠핑장', ->(c) { c['themaEnvrnCl'].to_s.include?('봄꽃') }],
    '눈꽃' => ['snow', '겨울 눈꽃 캠핑장', ->(c) { c['themaEnvrnCl'].to_s.include?('겨울눈꽃') }],
    '일몰' => ['sunset', '일몰 명소 캠핑장', ->(c) { c['themaEnvrnCl'].to_s.include?('일몰') }],
    '일출' => ['sunrise', '일출 명소 캠핑장', ->(c) { c['themaEnvrnCl'].to_s.include?('일출') }],
    '걷기' => ['trail', '걷기길 가까운 캠핑장', ->(c) { c['themaEnvrnCl'].to_s.include?('걷기길') }],
    '수상' => ['water-sports', '수상레저 캠핑장', ->(c) { "#{c['themaEnvrnCl']},#{c['posblFcltyCl']}".include?('수상레저') }],
    '트레일러' => ['trailer', '트레일러 입장 가능 캠핑장', ->(c) { c['trlerAcmpnyAt'] == 'Y' }],
    '장비대여' => ['rental', '텐트 빌려주는 캠핑장', ->(c) { c['eqpmnLendCl'].to_s.include?('텐트') }],
    '체험' => ['program', '체험 프로그램 있는 캠핑장', ->(c) { c['exprnProgrmAt'] == 'Y' }],
    '국공립' => ['public', '국립·공립 캠핑장', ->(c) { !c['facltDivNm'].to_s.empty? && c['facltDivNm'] != '민간' }]
  }.freeze

  class Generator < Jekyll::Generator
    safe true
    priority :low

    def generate(site)
      path = File.join(site.source, '_rawdata/camps.json')
      return unless File.exist?(path)

      rows = JSON.parse(File.read(path, encoding: 'utf-8')).reject { |c| c['slug'].to_s.empty? || c['manageSttus'] == '휴장' }
      items = rows.map do |c|
        sido = SIDO[c['doNm']] || c['doNm'].to_s
        sido = c['addr1'].to_s.split.first.to_s.then { |s| s.end_with?('광주광역시') ? '광주' : '전남' } if c['doNm'] == '전남광주통합특별시'
        extra = [c['lineIntro'].to_s.strip]
        extra << "반려동물 #{c['animalCmgCl']}" unless c['animalCmgCl'].to_s.empty?
        { name: c['facltNm'], url: "/camp/#{c['slug']}/", cats: KINDS.filter_map { |k, (_, _, test)| k if test.call(c) },
          sido: sido, city: c['sigunguNm'].to_s, dong: WooaCat.jibun_dong(c['addr1']), addr: c['addr1'],
          phone: c['tel'].to_s, sub: c['induty'].to_s, extra: extra.reject(&:empty?).join(' · '), raw: c }
      end

      builder = WooaCat::Builder.new(site, items, conf)
      n = builder.build
      site.pages.each do |page|
        sido = page.data['do_name']
        next unless sido && page.data['layout'] == 'region'

        page.data['catLinks'] = builder.links_for(sido, page.data['sigungu'])
      end
      Jekyll.logger.info 'CatGenerator:', "유형×지역 페이지 #{n}개"
    end

    private

    def conf
      {
        slugs: KINDS.to_h { |c, v| [c, v[0]] },
        labels: KINDS.to_h { |c, v| [c, v[1]] },
        title_tail: '예약·위치·시설',
        index_title: '유형별 캠핑장 찾기',
        index_lead: '글램핑, 카라반, 애견동반, 계곡 캠핑장처럼 원하는 유형을 고르면 지역별 목록을 볼 수 있습니다.',
        source: '한국관광공사 고캠핑 정보 기준입니다. 휴장 중으로 등록된 곳은 뺐습니다. 요금·예약·반려동물 조건은 캠핑장에 확인하세요.',
        stats: method(:stats),
        faq: [
          ['예약은 어떻게 하나요?', '캠핑장마다 온라인 실시간 예약, 전화, 현장 접수 등 방식이 다릅니다. 각 캠핑장 페이지에서 확인하세요.'],
          ['캠핑할 때 가장 주의할 점은?', '텐트 안에서 숯이나 가스 난방기를 쓰면 일산화탄소 중독 위험이 있습니다. 환기하고 경보기를 사용하세요.']
        ]
      }
    end

    def stats(list, _cat)
      lines = []
      raws = list.map { |i| i[:raw] }
      sites = %w[글램핑 카라반 오토]
      glamp = raws.count { |c| c['induty'].to_s.include?('글램핑') }
      caravan = raws.count { |c| c['induty'].to_s.include?('카라반') }
      auto = raws.count { |c| c['induty'].to_s.include?('자동차') }
      parts = sites.zip([glamp, caravan, auto]).select { |_, n| n.positive? }.map { |k, n| "#{k} #{WooaHub.comma(n)}곳" }
      lines << "운영 형태: #{parts.join(', ')}" unless parts.empty?
      pet = raws.count { |c| c['animalCmgCl'].to_s.start_with?('가능') }
      lines << "반려동물 동반 가능(소형견 한정 포함): #{WooaHub.comma(pet)}곳" if pet.positive?
      online = raws.count { |c| c['resveCl'].to_s.include?('온라인실시간') }
      lines << "온라인 실시간 예약: #{WooaHub.comma(online)}곳" if online.positive?
      fac = WooaHub.tally(raws.flat_map { |c| c['sbrsCl'].to_s.split(',') }).first(5)
      lines << "부대시설: #{fac.map { |f, n| "#{f} #{WooaHub.comma(n)}곳" }.join(', ')}" unless fac.empty?
      return '' if lines.empty?

      %(<ul class="hub-facts">#{lines.map { |l| "<li>#{WooaHub.h(l)}</li>" }.join}</ul>)
    end
  end
end
