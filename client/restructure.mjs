// Run once from the client/ folder:  node restructure.mjs
import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';

if (!fs.existsSync('lib/screens')) {
  console.error('Run this from client/ (lib/screens was not found).');
  process.exit(1);
}
const git = (...args) => execFileSync('git', args, { stdio: 'inherit' });

const H = 'screens/hosteller';
const A = 'screens/admin';
const C = 'features/complaints/presentation';

// Files nothing uses any more
const unused = [
  `${A}/admin_insights.dart`,
  `${A}/components/admin_search_bar.dart`,
  `${H}/ComplaintDetails/down_vote_button.dart`,
  `${H}/ComplaintDetails/up_vote_button.dart`,
  `${H}/ComplaintDetails/pop_menu.dart`,
  `${H}/ComplaintDetails/vote_count.dart`,
  'widgets/raise_card.dart',
];

// old path (file or folder/) -> new path, all inside lib/
const moves = [
  ['theme/', 'core/theme/'],
  ['screens/dialog_box.dart', 'core/widgets/dialog_box.dart'],
  [`${H}/widgets/progress_indicator.dart`, 'core/widgets/progress_indicator.dart'],
  [`${H}/widgets/empty_list.dart`, 'core/widgets/empty_list.dart'],

  ['class/issues.dart', 'features/complaints/domain/category.dart'],
  [`${H}/add_issue.dart`, `${C}/add_issue.dart`],
  [`${H}/add_complaint.dart`, `${C}/add_complaint.dart`],
  [`${H}/my_issues.dart`, `${C}/my_issues.dart`],
  [`${A}/admin_complaints.dart`, `${C}/admin_complaints.dart`],
  [`${H}/ComplaintDetails/`, `${C}/complaint_details/`],
  [`${H}/widgets/raise_card.dart`, `${C}/widgets/raise_card.dart`],
  [`${H}/widgets/form_widgets.dart`, `${C}/widgets/form_widgets.dart`],
  [`${H}/widgets/image_input.dart`, `${C}/widgets/image_input.dart`],
  [`${A}/widget/issue_card.dart`, `${C}/widgets/issue_card.dart`],

  [`${A}/approval.dart`, 'features/approvals/presentation/approval.dart'],
  [`${A}/approval_components/`, 'features/approvals/presentation/widgets/'],

  [`${H}/account.dart`, 'features/account/presentation/account.dart'],
  [`${H}/edit_profile.dart`, 'features/account/presentation/edit_profile.dart'],
  [`${H}/change_password.dart`, 'features/account/presentation/change_password.dart'],
  [`${A}/admin_account.dart`, 'features/account/presentation/admin_account.dart'],

  [`${H}/home.dart`, 'features/home/presentation/home.dart'],
  [`${H}/hosteller_tabs.dart`, 'features/home/presentation/hosteller_tabs.dart'],
  [`${H}/widgets/issue_button.dart`, 'features/home/presentation/widgets/issue_button.dart'],
  [`${A}/admin_home.dart`, 'features/home/presentation/admin_home.dart'],
  [`${A}/tabs.dart`, 'features/home/presentation/admin_tabs.dart'],
  [`${A}/components/`, 'features/home/presentation/admin_widgets/'],
  [`${A}/widget/`, 'features/home/presentation/admin_widgets/'],
];

const walk = (dir) =>
  fs.readdirSync(dir, { withFileTypes: true }).flatMap((e) => {
    const p = `${dir}/${e.name}`;
    return e.isDirectory() ? walk(p) : [p];
  });

// 1. delete unused files
for (const f of unused) if (fs.existsSync(`lib/${f}`)) git('rm', '-q', `lib/${f}`);
// the default counter-app test does not match this app
if (fs.existsSync('test/widget_test.dart')) git('rm', '-q', 'test/widget_test.dart');

// the barrel file must stop exporting the deleted search bar
const barrel = `lib/${A}/components/home_components.dart`;
fs.writeFileSync(barrel, fs.readFileSync(barrel, 'utf8').replace(/export 'admin_search_bar\.dart';\r?\n?/, ''));

// 2. work out every file's new path, then move
const renamed = new Map();
for (const file of walk('lib')) {
  const rel = file.slice(4);
  const rule = moves.find(([from]) => (from.endsWith('/') ? rel.startsWith(from) : rel === from));
  if (rule) renamed.set(rel, rule[0].endsWith('/') ? rule[1] + rel.slice(rule[0].length) : rule[1]);
}
for (const [from, to] of renamed) {
  fs.mkdirSync(path.posix.dirname(`lib/${to}`), { recursive: true });
  git('mv', `lib/${from}`, `lib/${to}`);
}

// 3. fix imports and path comments
for (const file of walk('lib').filter((f) => f.endsWith('.dart'))) {
  let text = fs.readFileSync(file, 'utf8');
  const before = text;
  for (const [from, to] of renamed) {
    text = text.replaceAll(`package:client/${from}`, `package:client/${to}`);
    text = text.replaceAll(`client/lib/${from}`, `client/lib/${to}`);
  }
  if (text !== before) fs.writeFileSync(file, text);
}

// the old Issues class is unused; only the Categories enum is needed
const category = 'lib/features/complaints/domain/category.dart';
fs.writeFileSync(category, fs.readFileSync(category, 'utf8').replace(/class Issues \{[\s\S]*$/, ''));

// 4. remove folders that are now empty
const prune = (dir) => {
  for (const e of fs.readdirSync(dir, { withFileTypes: true }))
    if (e.isDirectory()) prune(`${dir}/${e.name}`);
  if (fs.readdirSync(dir).length === 0) fs.rmdirSync(dir);
};
prune('lib');

console.log(`Moved ${renamed.size} files. Now run: flutter analyze`);