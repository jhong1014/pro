/* =========================================================
   생기부 ([생기부] 메뉴)
   - 학년도 · 학교마다 생기부 기재 대상자를 등록하고, 대상자마다
     영역(교과 세특 · 창체 · 행특 등) · 과목 · 활동 메모 · 기재 문안을 저장합니다.
   - 한 학생이 여러 영역 · 과목에 대상자로 들어갈 수 있어 학생 한 명이 여러 줄이 됩니다.
   - 학생 번호 · 이름을 그대로 적어 두어, 명단이 바뀌거나 학년도가 지나도 기록이 남습니다
     ([지난 학년도 조회] 탭에서 학년도 단위로 한꺼번에 봄).
   - 선생님(app_users에 등록된 계정)만 읽고 쓸 수 있습니다.
========================================================= */
create table if not exists public.sgb_entries (
  id          bigint generated always as identity primary key,
  school_year int  not null,
  semester    int  not null default 1 check (semester in (1, 2)),
  school      text not null check (length(trim(school)) > 0),
  class_name  text not null default '',            -- 예: 1-3
  number      int,
  name        text not null check (length(trim(name)) > 0),
  area        text not null default '세특',         -- 세특 · 개세특 · 자율 · 동아리 · 진로 · 행특
  subject     text not null default '',            -- 과목 (교과 세특일 때)
  memo        text not null default '',            -- 관찰 · 활동 메모 (기재하지 않는 참고용)
  content     text not null default '',            -- 기재 문안
  status      text not null default 'draft' check (status in ('draft', 'done')),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index if not exists sgb_entries_year_school_idx
  on public.sgb_entries (school_year, school, class_name, number);

alter table public.sgb_entries enable row level security;
drop policy if exists "allowed users full access" on public.sgb_entries;
create policy "allowed users full access" on public.sgb_entries for all to authenticated
  using ((select public.is_allowed_user())) with check ((select public.is_allowed_user()));
