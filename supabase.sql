-- 연제구 AI실무역량강화 및 시민활동가 양성과정 : 수강 신청서 저장용
-- Supabase 대시보드 → SQL Editor → New query 에 붙여 넣고 Run 하세요.

create table if not exists public.applications (
  id                  bigint generated always as identity primary key,
  created_at          timestamptz not null default now(),
  name                text not null check (char_length(name) between 1 and 30),
  phone               text not null check (phone ~ '^01[0-9]-?[0-9]{3,4}-?[0-9]{4}$'),
  age_group           text check (age_group in ('20~30대','40대','50대','60대','70대 이상')),
  completed_basic     boolean not null default false,          -- AI 기초과정 수료 여부 (우선 접수 기준)
  course              text not null check (course in ('중급과정','고급과정','동아리·재능기부')),
  motivation          text check (char_length(motivation) <= 500),
  volunteer_interest  boolean not null default false,          -- 재능기부 활동 관심
  privacy_agreed      boolean not null check (privacy_agreed = true),
  status              text not null default '접수'
                      check (status in ('접수','연락완료','반배정','수료','취소'))
);

comment on table public.applications is '연제구 AI 시민활동가 양성과정 수강 신청서';

-- 보안: 행 수준 보안(RLS) 켜기
alter table public.applications enable row level security;

-- 홈페이지 방문자(anon)는 "신청서 넣기"만 가능. 다른 사람 신청서는 볼 수 없음.
drop policy if exists "anyone can apply" on public.applications;
create policy "anyone can apply"
  on public.applications
  for insert
  to anon, authenticated
  with check (privacy_agreed = true and status = '접수');

-- 조회·수정·삭제 정책은 일부러 만들지 않았습니다.
-- 담당자는 Supabase 대시보드(Table Editor)에서 신청 내역을 확인하고 status를 바꾸면 됩니다.

-- 담당자용: 최근 신청 목록 보기 (SQL Editor에서 실행)
-- select created_at, name, phone, age_group, completed_basic, course, volunteer_interest, status
-- from public.applications
-- order by completed_basic desc, created_at;
