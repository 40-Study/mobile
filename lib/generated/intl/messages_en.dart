// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m18(absences, sessions, percent) =>
      "This class: ${absences}/${sessions} sessions missed (${percent}%)";

  static String m19(count) => "This class: ${count} absences in a row";

  static String m20(month, count) =>
      "Month ${month}: this will be absence number ${count}";

  static String m21(name) => "${name} has missed quite a few sessions";

  static String m22(minutes) =>
      "Code sent to your email, valid for ${minutes} min.";

  static String m23(id) => "Account ID: ${id}";

  static String m24(role) => "Added role ${role}";

  static String m25(count) =>
      "${Intl.plural(count, one: '1 day', other: '${count} days')} ago";

  static String m26(count) => "${count} h ago";

  static String m27(count) => "${count} min ago";

  static String m28(provider) => "Couldn\'t sign in with ${provider}";

  static String m29(provider) =>
      "Signing in with ${provider} is only available in production";

  static String m30(time) => "Expires in ${time}";

  static String m31(role) => "Added role ${role}";

  static String m32(field) => "Please enter ${field}";

  static String m33(earned, total) => "${earned} / ${total} badges earned";

  static String m34(blockNumber) => "Block ${blockNumber}";

  static String m35(provider) => "Cannot link with ${provider}";

  static String m36(provider) => "Cannot login with ${provider}";

  static String m37(error) => "Certificate issue error: ${error}";

  static String m38(count) => "${count} certificates earned";

  static String m39(role) => "Continue with ${role}";

  static String m40(courses, students) =>
      "${courses} courses • ${students} students";

  static String m0(days) => "In ${days} days";

  static String m41(count) => "${count} days learned";

  static String m1(days) => "${days} days ago";

  static String m42(message) => "Error: ${message}";

  static String m43(rate) => "${rate}% completed";

  static String m44(duration) => "${duration} minutes";

  static String m45(points) => "${points} points";

  static String m2(number) => "Flight #${number}";

  static String m3(id) => "Sample Item ${id}";

  static String m46(date) => "Joined ${date}";

  static String m4(date) => "Launched: ${date}";

  static String m5(launchedAt) => "Launched at: ${launchedAt}";

  static String m47(percent) => "passes at ${percent}% of tests";

  static String m48(verdict, passed, total, percent) =>
      "${verdict} · ${passed}/${total} tests (${percent}%)";

  static String m49(count) => "${count} lessons";

  static String m50(time) => "Resume from ${time}";

  static String m51(percent) => "Watched ${percent}%";

  static String m52(completed, total) =>
      "You have completed ${completed} / ${total} lessons";

  static String m53(provider) =>
      "Linking ${provider} is only available in production";

  static String m54(provider) => "Link with ${provider}";

  static String m55(name) =>
      "${name} has no readable text. Use a text PDF, DOCX or paste the content.";

  static String m56(count, time) =>
      "Following ${count} lecture segments (up to ${time})";

  static String m57(count) => "Given to AI · ${count} characters";

  static String m58(name, count) => "${name} · ${count} characters";

  static String m59(count) => "${count} / 12,000 characters";

  static String m60(count, time) => "${count} segments (up to ${time})";

  static String m61(count) => "${count} minutes";

  static String m6(mission) => "Mission: ${mission}";

  static String m62(count) => "${count} missions";

  static String m63(query) => "No cores found for \"${query}\"";

  static String m64(email) => "Enter the OTP sent to ${email}";

  static String m65(count) =>
      "${Intl.plural(count, zero: 'No linked children', one: '1 linked child', other: '${count} linked children')}";

  static String m66(max) => "Up to ${max} characters";

  static String m67(name) => "Asking about ${name}";

  static String m68(name) => "Ask about ${name}\'s learning";

  static String m69(name) => "Ask the assistant about ${name}";

  static String m70(name) => "Checking ${name}\'s scores and homework…";

  static String m71(scope) =>
      "Only ${scope} assignments could be checked; there may be overdue ones not shown";

  static String m72(count) => "the first ${count}";

  static String m73(status, date) => "${status}, ${date}";

  static String m74(count) => "Sent requests (${count})";

  static String m75(attended, total) =>
      "${attended}/${total} sessions attended";

  static String m76(orderNumber) =>
      "Order ${orderNumber} will be cancelled. You can buy again later.";

  static String m77(date) => "from ${date}";

  static String m78(count) => "${count} seats left";

  static String m79(code) => "Code ${code}";

  static String m80(name) => "Buying for ${name}";

  static String m81(count) => "Choose a class for ${count} course(s)";

  static String m82(date) => "Ordered by parent · ${date}";

  static String m83(count, max) => "Selected courses (${count}/${max})";

  static String m84(count) => "Total of ${count} course(s)";

  static String m85(count) => "All ${count} children";

  static String m86(name) => "${name} hasn\'t joined any class yet.";

  static String m87(score) => "Quiz score: ${score}";

  static String m88(name, percent) => "${name} is learning · ${percent}%";

  static String m89(name) => "${name} has an order awaiting payment.";

  static String m90(late, early) => "${late} / ${early} min";

  static String m91(time) => "Saved ${time}";

  static String m92(max) => "Message is at most ${max} characters.";

  static String m93(count) => "${count} sessions reviewed";

  static String m94(className) => "Absent: ${className}";

  static String m95(greeting) => "${greeting}, Family!";

  static String m96(greeting, name) => "${greeting}, ${name}!";

  static String m97(count) => "To do (${count})";

  static String m98(amount) => "Tuition ${amount}";

  static String m99(count) => "See all (${count})";

  static String m100(done, total) => "${done}/${total} sessions";

  static String m101(name) =>
      "${name} is finishing homework on time. Great job!";

  static String m102(count) =>
      "${Intl.plural(count, one: '1 day left', other: '${count} days left')}";

  static String m103(date) => "Due ${date}";

  static String m104(name) => "${name} currently has no homework to complete.";

  static String m105(date) => "Expired ${date}";

  static String m106(count) =>
      "${Intl.plural(count, one: '1 hour left', other: '${count} hours left')}";

  static String m107(date) => "Last submitted ${date}";

  static String m108(count) =>
      "Overdue by ${Intl.plural(count, one: '1 day', other: '${count} days')}";

  static String m109(scope) =>
      "${scope} The list isn\'t fully loaded; filter counts only include loaded assignments.";

  static String m110(count) => "Showing the first ${count} assignments.";

  static String m111(loaded, total) =>
      "Showing ${loaded}/${total} assignments.";

  static String m112(count) => "Submissions: ${count}";

  static String m113(date) => "DUE ${date}";

  static String m114(passed, total) => "${passed}/${total} test cases passed";

  static String m115(value) => "Previous: ${value}";

  static String m116(days) => "${days}-day streak";

  static String m117(count) => "${count} submitted";

  static String m118(label) => "${label} (unavailable)";

  static String m119(count) => "${count} awaiting review";

  static String m120(count) => "${count} not submitted";

  static String m121(count) => "${count} overdue";

  static String m122(count) => "${count} to submit";

  static String m123(count) =>
      "${Intl.plural(count, one: '1 class', other: '${count} classes')}";

  static String m124(count) => "${count} new comments this week";

  static String m125(count) => "${count} nearly overdue";

  static String m126(email) =>
      "The request sent to ${email} will be cancelled.";

  static String m127(date) => "Cancelled ${date}";

  static String m128(time) =>
      "Your child recently declined or removed the link. You can send a new request after ${time}.";

  static String m129(max) => "Message can be at most ${max} characters.";

  static String m130(date) => "Sent ${date} · waiting for your child";

  static String m131(date) => "Declined ${date}";

  static String m132(count) => "${count} recent sessions";

  static String m133(error) => "Error: ${error}";

  static String m134(name) =>
      "Material ${name} has no download link yet (unavailable).";

  static String m135(room) => "Room ${room}";

  static String m136(date) => "From ${date}";

  static String m137(room) => "Room ${room}";

  static String m138(date) => "Until ${date}";

  static String m139(reason) => "Reason: ${reason}";

  static String m140(note) => "Teacher\'s note: ${note}";

  static String m141(time) => "Sent at ${time}";

  static String m142(time) => "Checked in at ${time}";

  static String m143(minutes) => "${minutes} min late";

  static String m144(max) => "Reason must be at most ${max} characters.";

  static String m145(number) => "Session ${number}";

  static String m146(source) => "Source: ${source}";

  static String m147(time) => "Updated ${time}";

  static String m148(value) => "${value}/100";

  static String m149(hours, minutes) => "${hours} h ${minutes} min";

  static String m150(minutes) => "${minutes} min";

  static String m151(number) => "Order ${number}";

  static String m152(count) =>
      "${Intl.plural(count, one: '1 day left', other: '${count} days left')}";

  static String m153(count) =>
      "${Intl.plural(count, one: '1 hour left', other: '${count} hours left')}";

  static String m154(relationship) => "invites you to be their ${relationship}";

  static String m155(name) =>
      "Decline the invitation from ${name}? They can invite you again later.";

  static String m156(course, child) => "${course} (child: ${child})";

  static String m157(value) => "${value}B";

  static String m158(amount) => "Pay ${amount}";

  static String m159(value) => "${value}M";

  static String m160(value) => "${value}k";

  static String m161(name, date) => "Created by ${name} · ${date}";

  static String m162(name) => "${name} has not turned on Tuition access.";

  static String m163(time) => "Held until ${time}";

  static String m164(month) => "Month ${month}";

  static String m165(month) => "M${month}";

  static String m166(date) => "Ordered by child · ${date}";

  static String m167(label) => "${label} copied";

  static String m168(label) => "Copy ${label}";

  static String m169(time) => "Expires in ${time}";

  static String m170(seconds) =>
      "No transfer yet. The app will check again in ${seconds} s.";

  static String m171(date) => "linked since ${date}";

  static String m172(items) => "can see ${items}";

  static String m173(loaded, total) =>
      "Among ${loaded}/${total} loaded courses: ";

  static String m174(name) => "${name} isn\'t tracking any courses yet.";

  static String m175(loaded, total) => "Showing ${loaded}/${total} courses.";

  static String m176(studying, completed) =>
      "${studying} in progress · ${completed} completed";

  static String m177(name) => "No course recommendations for ${name} yet";

  static String m178(count) =>
      "${Intl.plural(count, one: '1 lesson', other: '${count} lessons')}";

  static String m179(hours, minutes) => "${hours} h ${minutes} min";

  static String m180(minutes) => "${minutes} min";

  static String m181(name) =>
      "${name} is no longer in this session, so its recording can\'t be opened.";

  static String m182(part) => "Part ${part}";

  static String m183(name, homework) =>
      "${name}, remember to finish ${homework}!";

  static String m184(weekday, date) => "${weekday} ${date}";

  static String m185(rate) => "Attendance ${rate}%";

  static String m186(subject) => "Topic: ${subject}";

  static String m187(name) => "Message ${name}";

  static String m188(name, subject, time, date, room, teacher) =>
      "${name}\'s schedule:\n• Subject: ${subject}\n• Time: ${time} on ${date}\n• Room: ${room}\n• Teacher: ${teacher}";

  static String m189(name) =>
      "You will no longer follow ${name}\'s schedule, progress and tuition. To link again you need to send a new request and your child must confirm.";

  static String m190(title) => "Delete \"${title}\"?";

  static String m191(value) => "reminder ${value} before";

  static String m192(count) =>
      "${Intl.plural(count, one: '1 day', other: '${count} days')}";

  static String m193(count) => "${count} h";

  static String m194(count) => "${count} min";

  static String m195(seconds) => "Resend in ${seconds}";

  static String m196(count) => "${count} reuses";

  static String m7(rocketName, rocketType) =>
      "Rocket: ${rocketName} (${rocketType})";

  static String m197(title) => "Open: ${title}";

  static String m198(start, end) => "${start} – ${end}";

  static String m199(time) => "Checked in ${time}";

  static String m200(reason) =>
      "Couldn\'t load notification settings. ${reason}";

  static String m201(session) =>
      "${session}. The teacher will no longer see this request.";

  static String m202(max) => "Reason can be at most ${max} characters";

  static String m203(name) => "Parent (${name})";

  static String m204(count) =>
      "${Intl.plural(count, one: '1 badge', other: '${count} badges')}";

  static String m205(count) =>
      "${Intl.plural(count, one: '1 badge unlocked', other: '${count} badges unlocked')}";

  static String m206(number) => "Lesson ${number}";

  static String m207(level) => "LEVEL ${level}";

  static String m208(level) => "Level ${level}";

  static String m209(percent, level) =>
      "${percent}% of level ${level} completed";

  static String m210(level) => "Progress to level ${level}";

  static String m211(hours) => "${hours} h";

  static String m212(count) =>
      "${Intl.plural(count, one: '1 lesson', other: '${count} lessons')}";

  static String m213(count) =>
      "${Intl.plural(count, one: '1 day', other: '${count} days')}";

  static String m214(count) =>
      "${Intl.plural(count, one: '1-day learning streak', other: '${count}-day learning streak')}";

  static String m215(minutes) => "Total study time: ${minutes} min";

  static String m216(xp) => "${xp} XP earned";

  static String m217(xp) => "${xp} XP";

  static String m218(name) => "Messaged ${name}";

  static String m219(title) => "Asking about: ${title}";

  static String m220(seconds) =>
      "You\'re sending too fast. Try again in ${Intl.plural(seconds, one: '1 second', other: '${seconds} seconds')}.";

  static String m221(count) =>
      "${Intl.plural(count, one: '1 course', other: '${count} courses')}";

  static String m222(count) => "All (${count})";

  static String m223(count) => "Completed (${count})";

  static String m224(count) => "In progress (${count})";

  static String m225(count) =>
      "${Intl.plural(count, one: '1 day left', other: '${count} days left')}";

  static String m226(date) => "Due ${date}";

  static String m227(score, max) => "Score ${score}/${max}";

  static String m228(time) => "Submitted on the web at ${time}";

  static String m229(label, count) => "${label} (${count})";

  static String m230(count) =>
      "${Intl.plural(count, one: '1 session', other: '${count} sessions')}";

  static String m231(count) =>
      "${Intl.plural(count, one: '1 minute late', other: '${count} minutes late')}";

  static String m232(count) =>
      "${count} courses will be removed from the cart.";

  static String m233(count) => "Choose a class for ${count} course(s)";

  static String m234(count) => "Cart (${count})";

  static String m235(count) => "Cart, ${count} courses";

  static String m236(count) => "Total · ${count} courses";

  static String m237(date) => "Issued on: ${date}";

  static String m238(name) => "Instructor: ${name}";

  static String m239(count) =>
      "${Intl.plural(count, one: '1 certificate issued', other: '${count} certificates issued')}";

  static String m240(name) => "Class ${name}";

  static String m241(amount) => "Applied: ${amount} off";

  static String m242(amount) => "Minimum order ${amount}";

  static String m243(date) => "from ${date}";

  static String m244(count) => "${count} seats left";

  static String m245(course, count) => "${course} · ${count} open classes";

  static String m246(time) => "Submitted at ${time}";

  static String m247(time) => "Saved ${time}";

  static String m248(time) => "Due ${time}";

  static String m249(seconds) =>
      "Run limit reached. Try again in ${seconds} s.";

  static String m250(time) => "Submission ${time}";

  static String m251(percent) => "late −${percent}%";

  static String m252(passed, total) => "${passed}/${total} tests";

  static String m253(key) => "Insert ${key}";

  static String m254(language) => "This exercise no longer allows ${language}.";

  static String m255(percent) => "Late −${percent}%";

  static String m256(time, memory) => "Limit ${time} s · ${memory} MB";

  static String m257(ms) => "${ms} ms";

  static String m258(score) => "${score} pts";

  static String m259(language, time) => "${language} · submitted ${time}";

  static String m260(time, count) =>
      "${time} left and ${count} problems not submitted. You can\'t submit after finishing.";

  static String m261(time) =>
      "${time} left. You can\'t submit after finishing.";

  static String m262(difficulty, points, time, memory) =>
      "${difficulty} · ${points} pts · ${time} s · ${memory} MB";

  static String m263(n) => "Sample ${n}";

  static String m264(passed, total) =>
      "Run · ${passed}/${total} samples correct";

  static String m265(n) => "Test ${n}";

  static String m266(amount) => "+${amount} bonus coins";

  static String m267(percent) => "−${percent}%";

  static String m268(amount, name) => "Gift ${amount} coins to ${name}?";

  static String m269(name) => "${name} has received the coins.";

  static String m270(amount) => "Gifted ${amount} coins";

  static String m271(balance) => "Not enough coins, balance ${balance}";

  static String m272(balance, left) =>
      "Balance ${balance} · ${left} left after gifting";

  static String m273(amount) => "Gift ${amount} coins";

  static String m274(coins, bonus) => "${coins} + ${bonus} coins";

  static String m275(amount) => "Balance: ${amount} coins";

  static String m276(title, amount) => "Redeem ${title} for ${amount} coins?";

  static String m277(amount) => "${amount} coins";

  static String m278(date) => "Today · ${date}";

  static String m279(answered, total) => "Answered ${answered}/${total}";

  static String m280(time) => "Answers will be published at ${time}.";

  static String m281(number) => "Certificate no. ${number}";

  static String m282(code) => "Code: ${code}";

  static String m283(date) => "Issued: ${date}";

  static String m284(percent) => "Certificate for scores from ${percent}";

  static String m285(number) => "Certificate no.: ${number}";

  static String m286(rank) => "Rank ${rank}";

  static String m287(title) => "Course: ${title}";

  static String m288(minutes) =>
      "${Intl.plural(minutes, one: '1 minute', other: '${minutes} minutes')}";

  static String m289(time) => "Ends: ${time}";

  static String m290(reason) => "Could not join: ${reason}";

  static String m291(name) => "View ${name}\'s profile";

  static String m292(count) =>
      "${Intl.plural(count, one: '1 participant', other: '${count} participants')}";

  static String m293(count, max) => "${count}/${max} participants";

  static String m294(points) => "${points} pts";

  static String m295(rank) => "Rank ${rank}";

  static String m296(from, to) => "Rank ${from}–${to}";

  static String m297(name) => "Voucher: ${name}";

  static String m298(count) =>
      "${Intl.plural(count, one: '1 question', other: '${count} questions')}";

  static String m299(index) => "Question ${index}";

  static String m300(time) =>
      "You are registered. The contest starts at ${time}.";

  static String m301(answers) => "Accepted answers: ${answers}";

  static String m302(text) => "Explanation: ${text}";

  static String m303(answer) => "Your answer: ${answer}";

  static String m304(score, total) => "Score from server: ${score}/${total}";

  static String m305(time) => "Starts: ${time}";

  static String m306(answered, total) =>
      "You answered ${answered}/${total} questions. You cannot change answers after submitting.";

  static String m307(reason) =>
      "Submission failed, your answers are kept. ${reason}";

  static String m308(time) => "Submitted at ${time}";

  static String m309(date) => "until ${date}";

  static String m310(category, instructor) => "${category} • ${instructor}";

  static String m311(lessons, sections) =>
      "${Intl.plural(sections, one: '1 section', other: '${sections} sections')} • ${Intl.plural(lessons, one: '1 lesson', other: '${lessons} lessons')}";

  static String m312(count, label) =>
      "${Intl.plural(count, one: '1 student', other: '${label} students')}";

  static String m313(count) => "Comments (${count})";

  static String m314(count) =>
      "${Intl.plural(count, one: '1 comment', other: '${count} comments')}";

  static String m315(max) => "Title must be at most ${max} characters";

  static String m316(min) => "Title must be at least ${min} characters";

  static String m317(late, early) => "${late} min / ${early} min";

  static String m318(count) => "${count} min";

  static String m319(active, total) => "${active}/${total} min";

  static String m320(index) => "EX ${index}";

  static String m321(count) => "Exercises (${count})";

  static String m322(completed, total) => "${completed}/${total} passed";

  static String m323(points) => "${points} pts";

  static String m324(minutes) => "${minutes}m";

  static String m325(date) => "Approved until ${date}";

  static String m326(date) => "Current due date: ${date}";

  static String m327(until, sent) => "Until ${until} · sent ${sent}";

  static String m328(note) => "\"${note}\" · You can request again.";

  static String m329(date) =>
      "Date of birth your parent entered: ${date}. Accepting replaces the date on your profile; if it\'s wrong, decline.";

  static String m330(name) =>
      "Are you sure you want to unlink from ${name}? The parent will no longer be able to follow your learning progress.";

  static String m331(name) =>
      "${name} will be removed from your friends, can\'t send you requests and won\'t appear in your searches.";

  static String m332(count) =>
      "${Intl.plural(count, one: '1 day', other: '${count} days')}";

  static String m333(count) =>
      "${Intl.plural(count, one: '1 hour', other: '${count} hours')}";

  static String m334(count) =>
      "${Intl.plural(count, one: '1 minute', other: '${count} minutes')}";

  static String m335(count) =>
      "${Intl.plural(count, one: '1 second', other: '${count} seconds')}";

  static String m336(time) =>
      "You can\'t send this person a request right now. Try again in ${time}";

  static String m337(count) =>
      "${Intl.plural(count, one: '1 friend request', other: '${count} friend requests')}";

  static String m338(count) => "Type at least ${count} characters to search";

  static String m339(name) => "You and ${name} will no longer be friends.";

  static String m340(count) => "Friends (${count})";

  static String m341(count) => "Requests (${count})";

  static String m342(done, total) => "Completed ${done}/${total}";

  static String m343(day, month) => "Goals for ${day}/${month}";

  static String m344(done, total) => "Done ${done}/${total}";

  static String m345(name) => "Graded by ${name}";

  static String m346(score, maxScore) => "${score}/${maxScore}";

  static String m347(name) => "${name} will become a member of the group.";

  static String m348(name) => "${name} will be removed and cannot join again.";

  static String m349(name) =>
      "Your request to join \"${name}\" will be withdrawn. You can send a new one later.";

  static String m350(name) => "Type \"${name}\" to delete";

  static String m351(max) => "Up to ${max} people per invite";

  static String m352(name, reason) => "${name}: ${reason}";

  static String m353(count) => "Invite (${count})";

  static String m354(count) => "Added ${count} to the group";

  static String m355(name) =>
      "You will no longer see messages and activity of \"${name}\".";

  static String m356(count) =>
      "The group already has ${Intl.plural(count, one: '1 member', other: '${count} members')}";

  static String m357(min, max) => "Must be between ${min} and ${max}";

  static String m358(count) =>
      "${Intl.plural(count, one: '1 member', other: '${count} members')}";

  static String m359(count, max) => "${count}/${max} members";

  static String m360(min, max) => "Name must be ${min}–${max} characters";

  static String m361(privacy) => "Privacy: ${privacy}";

  static String m362(name) => "The request from ${name} will be rejected.";

  static String m363(name) =>
      "${name} will be removed from the group and its chat.";

  static String m364(name) => "${name} will be able to join again.";

  static String m365(role) => "Your role: ${role}";

  static String m366(count) => "Notifications, ${count} unread";

  static String m367(email) =>
      "Could not open an email app. Please email ${email}.";

  static String m368(count) =>
      "${Intl.plural(count, one: '1 goal', other: '${count} goals')} left today";

  static String m369(name) => "Keep learning, ${name}!";

  static String m370(lesson) =>
      "Continue lesson ${lesson} in the course you\'re following.";

  static String m371(time) => "Next session · ${time}";

  static String m372(count) =>
      "${Intl.plural(count, one: '1 task', other: '${count} tasks')} to do";

  static String m373(count) =>
      "${Intl.plural(count, one: '1 session today', other: '${count} sessions today')}";

  static String m374(count) =>
      "${Intl.plural(count, one: '1 course', other: '${count} courses')}";

  static String m375(name) => "Courses by ${name}";

  static String m376(hours, minutes) => "${hours}h ${minutes}m";

  static String m377(minutes) => "${minutes}m";

  static String m378(count) =>
      "${Intl.plural(count, one: '1 year of experience', other: '${count} years of experience')}";

  static String m379(date) => "Joined ${date}";

  static String m380(count) =>
      "${Intl.plural(count, one: '1 lesson', other: '${count} lessons')}";

  static String m381(amount) => "${amount} ₫";

  static String m382(count) =>
      "${Intl.plural(count, one: '(1 review)', other: '(${count} reviews)')}";

  static String m383(course) => "Course: ${course}";

  static String m384(count) =>
      "${Intl.plural(count, one: '1 student', other: '${count} students')}";

  static String m385(points) =>
      "${Intl.plural(points, one: '1 point', other: '${points} points')}";

  static String m386(points) =>
      "${Intl.plural(points, one: '1 point', other: '${points} points')}";

  static String m387(rank) => "Rank ${rank}";

  static String m388(count) =>
      "Do any one activity before midnight to keep your ${Intl.plural(count, one: '1-day', other: '${count}-day')} streak.";

  static String m389(day) => "${day}: studied";

  static String m390(day) => "${day}: not studied";

  static String m391(count) =>
      "Streak freezes apply to your coin-reward streak (currently ${count} days), not to the learning streak above.";

  static String m392(count) =>
      "You\'ve been away for ${Intl.plural(count, one: '1 day', other: '${count} days')}. A short lesson today starts a new streak.";

  static String m393(count) =>
      "Your ${Intl.plural(count, one: '1-day', other: '${count}-day')} streak is about to break";

  static String m394(count) => "Longest ${count}";

  static String m395(current, longest) =>
      "${current} days in a row, longest ${longest}";

  static String m396(count) =>
      "It\'s been ${Intl.plural(count, one: '1 day', other: '${count} days')} since you last studied. Pick up where you left off, 10 minutes is enough.";

  static String m397(activities) =>
      "Any of these: ${activities}. One is enough for the day.";

  static String m398(count) =>
      "${Intl.plural(count, one: '1 part', other: '${count} parts')}";

  static String m399(percent) => "Lesson progress: ${percent}%";

  static String m400(section, lesson) =>
      "Section ${section} • Lesson ${lesson}";

  static String m401(duration) => "Total duration: ${duration}";

  static String m402(count) =>
      "${Intl.plural(count, one: '1 lesson', other: '${count} lessons')}";

  static String m403(count) =>
      "${Intl.plural(count, one: '1 lesson', other: '${count} lessons')}";

  static String m404(index, title) => "Lesson ${index}. ${title}";

  static String m405(count) =>
      "Unfinished exercises: ${count}.\n\nAre you sure you want to go to the next lesson?";

  static String m406(count) =>
      "${Intl.plural(count, one: '1 sub-lesson', other: '${count} sub-lessons')}";

  static String m407(done, total) => "${done}/${total} lessons";

  static String m408(max) => "Messages can be at most ${max} characters.";

  static String m409(count) =>
      "${Intl.plural(count, one: '1 other person in the room', other: '${count} other people in the room')}";

  static String m410(name) => "${name} (you)";

  static String m411(count) =>
      "${Intl.plural(count, one: '1 person in the room', other: '${count} people in the room')}";

  static String m412(time) => "Recording ${time}";

  static String m413(name) => "${name} · Screen";

  static String m414(count) => "${count} min";

  static String m415(name) => "Remove ${name}";

  static String m416(count) =>
      "${Intl.plural(count, one: '1 member', other: '${count} members')}";

  static String m417(name) => "${name} is typing…";

  static String m418(count) => "Messages, ${count} unread";

  static String m419(text) => "You: ${text}";

  static String m420(time) => "At ${time}";

  static String m421(count, max) => "${count}/${max}";

  static String m422(count) =>
      "${Intl.plural(count, one: '1 day ago', other: '${count} days ago')}";

  static String m423(count) => "Your notes (${count})";

  static String m424(count) =>
      "${Intl.plural(count, one: '1 hour ago', other: '${count} hours ago')}";

  static String m425(count) =>
      "${Intl.plural(count, one: '1 minute ago', other: '${count} minutes ago')}";

  static String m426(max) => "Notes can be at most ${max} characters.";

  static String m427(count) => "${count} d";

  static String m428(count) => "${count} h";

  static String m429(count) => "${count} min";

  static String m430(first, count) => "${first} + ${count} more";

  static String m431(code) => "Cancel order ${code}?";

  static String m432(coins) => "Buy ${coins} coins";

  static String m433(count) => "${count} courses";

  static String m434(code) => "Order ${code}";

  static String m435(time) => "Check again in ${time}";

  static String m436(coins) => "${coins} coins added to your wallet.";

  static String m437(time) => "Available again at ${time}";

  static String m438(remaining, limit) => "${remaining}/${limit} requests left";

  static String m439(time) => "Resets at ${time}";

  static String m440(max) => "At most ${max} characters";

  static String m441(section) => "Hide ${section}";

  static String m442(max) => "Limit of ${max} reached";

  static String m443(name) => "Remove ${name}";

  static String m444(section) => "Show ${section}";

  static String m445(date) => "Updated ${date}";

  static String m446(count) =>
      "${Intl.plural(count, one: '1 activity', other: '${count} activities')}";

  static String m447(date) => "Joined: ${date}";

  static String m448(progress, next) => "${progress}% to level ${next}";

  static String m449(level, progress) => "${level} (${progress}%)";

  static String m450(count) =>
      "${Intl.plural(count, one: '1 course', other: '${count} courses')}";

  static String m451(level) => "Level ${level}";

  static String m452(points) => "${points} points";

  static String m453(days) => "${days}-day streak";

  static String m454(day, minutes) => "${day}: ${minutes} min";

  static String m455(minutes) => "${minutes} min total";

  static String m456(count) =>
      "${Intl.plural(count, one: '1 attempt left', other: '${count} attempts left')}";

  static String m457(percent) => "+${percent}% above standard";

  static String m458(percent) => "${percent}% short";

  static String m459(percent) => "Passing (≥${percent}%)";

  static String m460(flagged) =>
      "You have ${flagged} question(s) flagged for review.\n\nAre you sure you want to submit now?";

  static String m461(count) =>
      "You have ${count} unanswered question(s).\n\nAre you sure you want to submit now?";

  static String m462(count, flagged) =>
      "You have ${count} unanswered question(s) and ${flagged} flagged for review.\n\nAre you sure you want to submit now?";

  static String m463(current, total, answered) =>
      "Question ${current}/${total} • Answered ${answered}/${total}";

  static String m464(minutes) => "${minutes} min";

  static String m465(seconds) => "${seconds} sec";

  static String m466(time) => "today ${time}";

  static String m467(count) => "Flagged (${count})";

  static String m468(percent) => "${percent}% correct";

  static String m469(days) => "🔥 ${days}-day streak";

  static String m470(minutes) => "${minutes}m max";

  static String m471(count) =>
      "You have ${Intl.plural(count, one: '1 retake', other: '${count} retakes')} left • Review the lecture and try again to unlock";

  static String m472(seconds) => "${seconds}s/question";

  static String m473(answered, total) => "QUESTION GRID (${answered}/${total})";

  static String m474(percent) => "Pass rate: ${percent}%";

  static String m475(answered, total) =>
      "PROGRESS: ${answered}/${total} QUESTIONS";

  static String m476(count) =>
      "${Intl.plural(count, one: '1 question', other: '${count} questions')}";

  static String m477(index) => "Question ${index}";

  static String m478(current, total) => "Question ${current} / ${total}";

  static String m479(percent) => "Score: ${percent}%";

  static String m480(percent) => "Score: ${percent}% • not synced";

  static String m481(count) => "Submit (${count} unanswered)";

  static String m482(date) => "Handled on ${date}";

  static String m483(type, date) => "${type} · sent ${date}";

  static String m484(count) =>
      "${Intl.plural(count, one: '1 review', other: '${count} reviews')}";

  static String m485(count) => "Helpful (${count})";

  static String m486(count) =>
      "${Intl.plural(count, one: '1 star', other: '${count} stars')}";

  static String m487(count) =>
      "${Intl.plural(count, one: '1 activity', other: '${count} activities')}";

  static String m488(count) =>
      "${Intl.plural(count, one: '1 day', other: '${count} days')} with classes";

  static String m489(month, year) => "Month ${month}/${year}";

  static String m490(name) => "Teacher: ${name}";

  static String m491(query) =>
      "No results for \"${query}\". Try another keyword.";

  static String m492(course) => "In ${course}";

  static String m493(count) =>
      "${Intl.plural(count, one: '1 lesson', other: '${count} lessons')}";

  static String m494(course) => "Opens the lesson containing it · ${course}";

  static String m495(rating) => "Learner rating: ${rating}";

  static String m496(count) =>
      "${Intl.plural(count, one: '1 result', other: '${count} results')}";

  static String m497(count) => "See all ${count} lessons";

  static String m498(count) => "See all ${count} quizzes";

  static String m499(lessons, minutes) =>
      "${Intl.plural(lessons, one: '1 lesson', other: '${lessons} lessons')} • ${minutes} min";

  static String m500(index, title) => "Section ${index}: ${title}";

  static String m501(number) => "Session ${number}";

  static String m502(price) => "Buy 1 freeze · ${price}";

  static String m503(days) => "Current streak · longest ${days} days";

  static String m504(amount) => "${amount} off";

  static String m505(date) => "Expires: ${date}";

  static String m506(date) => "Ends ${date}";

  static String m507(count) => "${count} left";

  static String m508(amount) => "max ${amount}";

  static String m509(amount) => "Orders from ${amount}";

  static String m510(count) => "Saved (${count})";

  static String m511(amount) => "${amount} points";

  static String m512(alt) => "[Image: ${alt}]";

  static String m513(lesson, minutes) => "Lesson ${lesson} · ${minutes} min";

  static String m514(index, title) => "Lesson ${index}. ${title}";

  static String m515(version, build) => "${version} (${build})";

  static String m516(earned, total) => "Unlocked ${earned}/${total} badges";

  static String m517(percent) => "${percent}% complete";

  static String m8(percentage) => "${percentage}% success";

  static String m518(name, date) =>
      "${name} will be marked excused for ${date}.";

  static String m519(info) => "Certificates: ${info}";

  static String m520(reason) => "Reason: ${reason}";

  static String m521(count, max) => "Resubmitted ${count}/${max} times";

  static String m522(n) => "${n} years";

  static String m523(date) => "Due ${date}";

  static String m524(languages) => "Languages: ${languages}";

  static String m525(percent, days) => "−${percent}%/day · max ${days} days";

  static String m526(percent) => "Allowed · −${percent}%/day";

  static String m527(count) => "View submissions (${count})";

  static String m528(date) => "due ${date}";

  static String m529(count) => "All ${count}";

  static String m530(count) => "Marked ${count} students: Present";

  static String m531(count) => "${count} absent";

  static String m532(count) => "${count} excused";

  static String m533(count) => "${count} late";

  static String m534(count) => "${count} present";

  static String m535(count) => "Exceptions ${count}";

  static String m536(time) =>
      "Attendance opens when the session starts (${time})";

  static String m537(count) => "${count} students not marked";

  static String m538(name, status) => "${name}: ${status}. Tap to change";

  static String m539(count) =>
      "Applies to all ${count} students. Saved only when you tap Save.";

  static String m540(name) => "\"${name}\" will be removed from the lesson.";

  static String m541(count) => "Materials (${count})";

  static String m542(name) => "Note · ${name}";

  static String m543(error) =>
      "Couldn\'t confirm the save. Your edits are kept.\n${error}";

  static String m544(students, marked) =>
      "${students} students · ${marked} with status";

  static String m545(count) => "${count} pending";

  static String m546(date) => "Due ${date}";

  static String m547(count) => "Absent ${count}";

  static String m548(count) => "${count} absent";

  static String m549(count) => "Needs attention ${count}";

  static String m550(count) => "Excused ${count}";

  static String m551(count) => "${count} excused";

  static String m552(count) => "Late ${count}";

  static String m553(count) => "${count} late";

  static String m554(count) => "Missing ${count}";

  static String m555(present, total) => "${present}/${total} present";

  static String m556(absent, total) => "absent ${absent}/${total} sessions";

  static String m557(name) => "Attendance · ${name}";

  static String m558(count) =>
      "${Intl.plural(count, one: '1 student', other: '${count} students')}";

  static String m559(date) => "Enrollment date: ${date}";

  static String m560(status) => "Enrollment status: ${status}";

  static String m561(count) => "${count} columns";

  static String m562(date) => "joined ${date}";

  static String m563(month) => "M${month}";

  static String m564(time) => "Opens at ${time}";

  static String m565(count) => "${count} requests";

  static String m566(name) => "Remove ${name} from the class?";

  static String m567(className, number) => "${className} · Session ${number}";

  static String m568(number) => "Session ${number}";

  static String m569(date) => "Joined ${date}";

  static String m570(count) => "${count} students";

  static String m571(role) => "${role} · you";

  static String m572(workplace) =>
      "You have no accessible classes at ${workplace}.";

  static String m573(workplace) =>
      "You have no assigned classes at ${workplace}.";

  static String m574(name) => "Parent · ${name}";

  static String m575(type) => "Add ${type}";

  static String m576(type) => "Edit ${type}";

  static String m577(time) => "End: ${time}";

  static String m578(questions, minutes) =>
      "${questions} questions · ${minutes} minutes";

  static String m579(title, count) => "${title} (${count} questions)";

  static String m580(reason) => "Changes needed: ${reason}";

  static String m581(score) => "${score} points";

  static String m582(time) => "Start: ${time}";

  static String m583(status, count) =>
      "${status} · ${Intl.plural(count, one: '1 participant', other: '${count} participants')}";

  static String m584(lessons) => "Lessons without content:\n${lessons}";

  static String m585(count) =>
      "${Intl.plural(count, one: '1 lesson', other: '${count} lessons')}";

  static String m586(count) =>
      "${Intl.plural(count, one: '1 student', other: '${count} students')}";

  static String m587(page, total) => "Page ${page} · ${total} courses";

  static String m588(count) =>
      "${Intl.plural(count, one: '1 course', other: '${count} courses')} · Personal";

  static String m589(error) => "Couldn\'t delete: ${error}";

  static String m590(author, count) =>
      "${author} · ${Intl.plural(count, one: '1 reply', other: '${count} replies')}";

  static String m591(place) => "Teacher · ${place}";

  static String m592(amount) => "Minimum withdrawal ${amount}";

  static String m593(amount) => "Minimum withdrawal: ${amount}";

  static String m594(date) => "Sent ${date}";

  static String m595(amount) => "Withdraw ${amount}";

  static String m596(page, total) => "Page ${page} · ${total} students";

  static String m597(progress, date) =>
      "Progress ${progress}%\nEnrolled: ${date}";

  static String m9(field) =>
      "The field \"${field}\" is invalid. Please check and try again.";

  static String m598(count) => "${count} parent(s) alerted";

  static String m599(score) => "${score} pts";

  static String m600(count) => "See all ${count}";

  static String m601(index) => "Delete test case ${index}";

  static String m602(languages, seconds, memory) =>
      "${languages} · ${seconds} s/test case · ${memory} MB";

  static String m603(title) => "Delete \"${title}\"?";

  static String m604(number) => "Edit test ${number}";

  static String m605(count) => "${count} submissions · newest first";

  static String m606(name) => "Submission · ${name}";

  static String m607(passed, total) => "${passed}/${total} tests";

  static String m10(min, max) =>
      "Enter a whole number from ${min} to ${max} MB";

  static String m608(index, visibility) => "Test case ${index} · ${visibility}";

  static String m11(min, max) =>
      "Enter a whole number from ${min} to ${max} seconds";

  static String m609(field) => "${field} is invalid.";

  static String m610(date) => "Finalized: ${date}";

  static String m611(value) =>
      "Weighted average: ${value} (calculated, not editable)";

  static String m612(value) => "Avg ${value}";

  static String m613(value) => "GPA ${value}";

  static String m614(value) => "Edited manually · calculated: ${value}";

  static String m615(rank) => "Rank ${rank}";

  static String m616(field) => "Please enter ${field}";

  static String m617(name) => "Actions for column ${name}";

  static String m618(name) =>
      "Delete the configuration of column “${name}”? Students\' saved grades are kept. This doesn\'t delete grades or recalculate final results.";

  static String m619(name, max, weight) =>
      "${name} · /${max} · weight ${weight}";

  static String m620(type, weight) => "${type} · weight ${weight}";

  static String m621(max, weight) => "Max score ${max} · Weight ${weight}";

  static String m622(count) => "${count} columns are not fully entered.";

  static String m623(name, max) => "${name} · max ${max}";

  static String m624(feedback, weight, gradedBy, gradedAt) =>
      "${feedback}\nWeight ${weight} · ${gradedBy} · ${gradedAt}";

  static String m625(time) => "${time} · can\'t be edited";

  static String m626(max) => "Max ${max}";

  static String m627(count) => "Save grades (${count} errors)";

  static String m628(count) => "Save ${count} new grades";

  static String m629(count) => "${count} saved grades";

  static String m630(id, error) => "Student ${id}: ${error}";

  static String m631(types) => "Valid types: ${types}";

  static String m632(weight) => "weight ${weight}";

  static String m633(count) => "${count} absence requests";

  static String m634(name) => "Take attendance: ${name}";

  static String m635(count) => "${count} completed";

  static String m636(name) => "Hi ${name}";

  static String m637(count) =>
      "${Intl.plural(count, one: '1 session', other: '${count} sessions')}";

  static String m638(time) => "${time} session is over";

  static String m639(date) => "Due ${date}";

  static String m640(value) => "Weighted average ${value}";

  static String m641(date) => "joined ${date}";

  static String m642(date) => "last studied ${date}";

  static String m643(attendance, submission, score) =>
      "attendance ${attendance} · submitted ${submission} · avg ${score}";

  static String m644(number) => "Session ${number}";

  static String m645(count) => "Needs attention (${count})";

  static String m646(month) => "M${month}";

  static String m647(name) => "Substitute: ${name}";

  static String m12(note) => "Reviewer note: ${note}";

  static String m648(name) => "substitute: ${name}";

  static String m649(time) => "Reviewed at ${time}";

  static String m650(reason, name) => "${reason} · substitute: ${name}";

  static String m651(count) => "To review (${count})";

  static String m652(minutes) => "${minutes} min";

  static String m653(error) =>
      "Couldn\'t turn on the device. Check camera/microphone permissions. ${error}";

  static String m654(name) => "Live · ${name}";

  static String m655(time) => "Recording · ${time}";

  static String m656(name) => "\"${name}\" will be removed from this session.";

  static String m657(n) => "Part ${n}";

  static String m658(time) => "Scheduled: ${time}";

  static String m659(count) => "${count} attempts";

  static String m660(count) => "Draft created with ${count} test cases";

  static String m661(count) => "Pending (${count})";

  static String m662(name, date) => "${name} · until ${date}";

  static String m663(date) => "sent ${date}";

  static String m664(name) => "${name} requests an extension";

  static String m665(date) => "Extended until ${date}";

  static String m666(date) => "Extended until ${date}";

  static String m667(date) => "Extension requested until ${date} · pending";

  static String m668(count) => "Finalize ${count}";

  static String m669(count) => "Finalize ${count} grades";

  static String m670(count) => "Finalized ${count} grades";

  static String m671(count) => "Not submitted (${count})";

  static String m672(value) => "Many compile errors (${value}%).";

  static String m673(number, value) =>
      "Test ${number} fails in ${value}% of runs.";

  static String m674(value) => "Low pass rate (${value}%).";

  static String m675(count) =>
      "${count} finalized grades are not updated automatically; please review them.";

  static String m676(count) => "Queued ${count} submissions for regrading";

  static String m677(time) => "Can remind again after ${time}";

  static String m678(count) => "Remind ${count}";

  static String m679(count, time) =>
      "${count} students were just reminded; remind again after ${time}";

  static String m680(date) => "reminded ${date}";

  static String m681(count) => "Reminded ${count} students";

  static String m682(date) => "submitted ${date}";

  static String m683(failed, run) => "Failed ${failed}/${run} runs";

  static String m684(number) => "Test ${number}";

  static String m685(passed, total) => "${passed}/${total} tests";

  static String m686(count) => "Give zero to ${count} students?";

  static String m687(count) => "Gave zero to ${count} students";

  static String m688(name) =>
      "Delete “${name}” along with all its content. This can\'t be undone.";

  static String m689(name) =>
      "Delete “${name}” along with all its lessons and content. This can\'t be undone.";

  static String m690(sections, lessons) =>
      "${Intl.plural(sections, one: '1 chapter', other: '${sections} chapters')} · ${Intl.plural(lessons, one: '1 lesson', other: '${lessons} lessons')}";

  static String m691(page) => "Page ${page}";

  static String m692(page) => "Page ${page}";

  static String m693(page, total) => "Page ${page} / ${total}";

  static String m694(rating, count) => "${rating} ★ · ${count} students";

  static String m695(n) => "${n} years of experience";

  static String m696(index) => "Answer ${index}";

  static String m697(index) => "Delete answer ${index}";

  static String m698(text) => "Explanation: ${text}";

  static String m699(count) =>
      "The quiz will be removed from the lessons using it and students won\'t be able to review ${count} attempts anymore.";

  static String m700(title) => "Delete \"${title}\"?";

  static String m701(points, type) => "${points} points · ${type}";

  static String m702(pass, attempts) =>
      "Pass: ${pass}% · Up to ${attempts} attempts";

  static String m703(offsets) => "${offsets} before";

  static String m704(count) => "${count} day";

  static String m705(count) => "${count} hr";

  static String m706(count) => "${count} min";

  static String m707(count) =>
      "${Intl.plural(count, one: '1 question', other: '${count} questions')}";

  static String m708(reason) => "Rejection reason: ${reason}";

  static String m709(name, className) =>
      "${name} will become an assistant of ${className}.";

  static String m710(className) =>
      "This teacher will become the primary teacher of ${className}.";

  static String m711(name) => "Make ${name} the primary teacher?";

  static String m712(name) => "${name} will become an assistant";

  static String m713(message) => "${message} · Try again";

  static String m714(error) => "Couldn\'t save. ${error}";

  static String m715(room) => "Room ${room}";

  static String m716(n) => "Session ${n}";

  static String m717(count, date) =>
      "${Intl.plural(count, one: '1 teaching session', other: '${count} teaching sessions')} · ${date}";

  static String m718(error) => "Couldn\'t save. ${error}";

  static String m719(count) =>
      "${Intl.plural(count, one: '1 session', other: '${count} sessions')}";

  static String m720(max) => "Score must be between 0 and ${max}.";

  static String m721(reason) => "Cancellation reason: ${reason}";

  static String m722(room) => "Room: ${room}";

  static String m723(error) => "Couldn\'t update: ${error}";

  static String m724(count) => "${count} h";

  static String m725(count) => "${count} min";

  static String m726(start, end) =>
      "From ${start} to ${end} today. Students are notified when the room opens.";

  static String m727(pct) => "${pct}% right first try";

  static String m728(n) => "${n} answers";

  static String m729(n) => "Question ${n}";

  static String m730(pct) => "${pct}% wrong";

  static String m731(count) => "attempt ${count}";

  static String m13(count) => "${count} attempts";

  static String m14(score) => "best ${score}";

  static String m732(verdict, score, time, memory) =>
      "Result: ${verdict}\nScore: ${score}\nTime: ${time} · Memory: ${memory}";

  static String m733(count, date, language) =>
      "Attempt ${count} · ${date} · ${language}";

  static String m15(count) =>
      "One row per student, showing the latest attempt. ${count} students submitted.";

  static String m16(submitted, total) =>
      "One row per student, showing the latest attempt. ${submitted}/${total} students submitted.";

  static String m734(language, passed, total, createdAt) =>
      "${language} · ${passed}/${total} testcase\n${createdAt}";

  static String m735(count) =>
      "${Intl.plural(count, one: '1 tag', other: '${count} tags')} selected";

  static String m736(input, output) => "Input: ${input}\nOutput: ${output}";

  static String m737(number) => "Testcase ${number}";

  static String m738(count) => "From ${count} sessions";

  static String m739(days) => "${days} days";

  static String m740(min, max) => "Value must be between ${min} and ${max}.";

  static String m741(count) => "From ${count} assignments";

  static String m742(min, max) => "From ${min} to ${max}";

  static String m743(percent, window) =>
      "${percent}% over the last ${window} assignments";

  static String m744(count) => "${count} awaiting finalization";

  static String m745(date) => "due ${date}";

  static String m746(reason) => "Reason: ${reason}";

  static String m747(name, assignment, date) =>
      "${name} asks to extend ${assignment} until ${date}.";

  static String m748(name, date) => "${name} asks until ${date}";

  static String m749(count) => "Finalized grades for ${count} students";

  static String m750(count) => "${count} keep the manually entered grade";

  static String m751(count) => "${count} students will be finalized";

  static String m752(count) =>
      "${count} skipped (manual grading, not graded yet, not passed or already final)";

  static String m753(count) => "${count} grading errors";

  static String m754(count) => "${count} need manual grading";

  static String m755(count) => "${count} not submitted";

  static String m756(count) => "${count} more";

  static String m757(count) => "Queued ${count} submissions for regrading.";

  static String m758(count) =>
      "${count} finalized grades will not change; review them.";

  static String m759(count) => "Reminded ${count} students";

  static String m760(count) => "${count} skipped, reminded recently";

  static String m761(date) => "scheduled for ${date}";

  static String m762(count) => "${count} pending too long";

  static String m763(submitted, total) => "${submitted}/${total} submitted";

  static String m764(count) => "${count} awaiting finalization";

  static String m765(count) => "${count} extension requests";

  static String m766(count) => "${count} overdue";

  static String m767(count) => "${count} stuck grading";

  static String m768(percent) => "${percent}% uploaded";

  static String m17(percent) => "Paused at ${percent}%";

  static String m769(amount) => "Cancel the ${amount} withdrawal request?";

  static String m770(error) => "Couldn\'t cancel: ${error}";

  static String m771(digits) => "Account number: ••••${digits}";

  static String m772(value) => "Amount: ${value}";

  static String m773(value) => "Bank: ${value}";

  static String m774(value) => "Buyer: ${value}";

  static String m775(value) => "Course: ${value}";

  static String m776(value) => "Account holder: ${value}";

  static String m777(value) => "Order: ${value}";

  static String m778(value) => "Rejection reason: ${value}";

  static String m779(value) => "Status: ${value}";

  static String m780(value) => "Time: ${value}";

  static String m781(value) => "Transfer ID: ${value}";

  static String m782(amount) => "fee returned ${amount}";

  static String m783(amount) => "fee ${amount}";

  static String m784(order, date) => "Order ${order} · ${date}";

  static String m785(count) => "Pending (${count})";

  static String m786(bank) => "Withdraw to ${bank}";

  static String m787(number) => "Weekday ${number}";

  static String m788(amount, bank, account, holder) =>
      "Withdraw ${amount} to ${bank} · ${account}\nAccount holder: ${holder}?";

  static String m789(error) => "Couldn\'t switch workplace. ${error}";

  static String m790(label) => "Workplace · ${label}";

  static String m791(provider) => "Unlink ${provider}";

  static String m792(provider) =>
      "You will not be able to log in with ${provider} after unlinking. Are you sure?";

  static String m793(provider) => "Unlinked ${provider}";

  static String m794(version) => "Version ${version}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "aboutSettingsItem": MessageLookupByLibrary.simpleMessage("About"),
    "aboutSettingsItemDescription": MessageLookupByLibrary.simpleMessage(
      "Version, links, feedback",
    ),
    "aboutYourself": MessageLookupByLibrary.simpleMessage("About yourself"),
    "aboutYourselfHint": MessageLookupByLibrary.simpleMessage(
      "Write a few lines about you...",
    ),
    "absenceWarningClassRate": m18,
    "absenceWarningConsecutive": m19,
    "absenceWarningFooter": MessageLookupByLibrary.simpleMessage(
      "You can still send it; the teacher will see these numbers.",
    ),
    "absenceWarningMonthly": m20,
    "absenceWarningTitleChild": m21,
    "absenceWarningTitleChildGeneric": MessageLookupByLibrary.simpleMessage(
      "Your child has missed quite a few sessions",
    ),
    "absenceWarningTitleSelf": MessageLookupByLibrary.simpleMessage(
      "You\'ve missed quite a few sessions",
    ),
    "accountCommunityCertHint": MessageLookupByLibrary.simpleMessage(
      "Check a certificate number",
    ),
    "accountCommunityForumHint": MessageLookupByLibrary.simpleMessage(
      "Q&A and discussions",
    ),
    "accountCommunityFriendsHint": MessageLookupByLibrary.simpleMessage(
      "Friends and friend requests",
    ),
    "accountCommunityGroupsHint": MessageLookupByLibrary.simpleMessage(
      "Study groups with friends",
    ),
    "accountDeleteConfirmAction": MessageLookupByLibrary.simpleMessage(
      "Delete",
    ),
    "accountDeleteConfirmBody": MessageLookupByLibrary.simpleMessage(
      "You cannot restore this account yourself.",
    ),
    "accountDeleteConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Delete account now?",
    ),
    "accountDeleteEffectContent": MessageLookupByLibrary.simpleMessage(
      "Purchased courses, coins and certificates can no longer be accessed.",
    ),
    "accountDeleteEffectDisabled": MessageLookupByLibrary.simpleMessage(
      "The account is disabled and can no longer sign in.",
    ),
    "accountDeleteEffectSignedOut": MessageLookupByLibrary.simpleMessage(
      "You are signed out on every device.",
    ),
    "accountDeleteEffectTeacherBalance": MessageLookupByLibrary.simpleMessage(
      "Teachers must withdraw their whole wallet balance and wait for pending withdrawals first.",
    ),
    "accountDeleteEffectsTitle": MessageLookupByLibrary.simpleMessage(
      "What happens",
    ),
    "accountDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "Could not delete the account. Please try again.",
    ),
    "accountDeleteHasBalance": MessageLookupByLibrary.simpleMessage(
      "Your wallet still has a balance or a pending withdrawal. Withdraw everything before deleting.",
    ),
    "accountDeleteHeading": MessageLookupByLibrary.simpleMessage(
      "Delete account permanently",
    ),
    "accountDeleteKeep": MessageLookupByLibrary.simpleMessage("Keep account"),
    "accountDeleteOtpExpired": MessageLookupByLibrary.simpleMessage(
      "The code expired or was not sent. Get a new code.",
    ),
    "accountDeleteOtpHint": MessageLookupByLibrary.simpleMessage(
      "This Google/Facebook account has no password. Send a confirmation code to your email, then enter the 6 digits.",
    ),
    "accountDeleteOtpInvalid": MessageLookupByLibrary.simpleMessage(
      "Incorrect code",
    ),
    "accountDeleteOtpLabel": MessageLookupByLibrary.simpleMessage(
      "6-digit code",
    ),
    "accountDeleteOtpRateLimited": MessageLookupByLibrary.simpleMessage(
      "You requested too many codes. Try again in a few minutes.",
    ),
    "accountDeleteOtpResend": MessageLookupByLibrary.simpleMessage(
      "Resend code",
    ),
    "accountDeleteOtpSend": MessageLookupByLibrary.simpleMessage("Send code"),
    "accountDeleteOtpSent": m22,
    "accountDeleteOtpTooManyAttempts": MessageLookupByLibrary.simpleMessage(
      "Too many wrong tries. Get a new code.",
    ),
    "accountDeleteOtpUnavailable": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t send the code. Please try again later.",
    ),
    "accountDeletePasswordLabel": MessageLookupByLibrary.simpleMessage(
      "Enter your password to confirm",
    ),
    "accountDeleteRowSubtitle": MessageLookupByLibrary.simpleMessage(
      "Permanently disable this account",
    ),
    "accountDeleteSubmit": MessageLookupByLibrary.simpleMessage(
      "Delete permanently",
    ),
    "accountDeleteUseOtp": MessageLookupByLibrary.simpleMessage(
      "This account has no password: confirm with the code sent to your email.",
    ),
    "accountDeleteUsePassword": MessageLookupByLibrary.simpleMessage(
      "This account has a password: confirm with your password.",
    ),
    "accountDeleteWrongPassword": MessageLookupByLibrary.simpleMessage(
      "Incorrect password",
    ),
    "accountId": m23,
    "accountInfo": MessageLookupByLibrary.simpleMessage("Account Information"),
    "accountLabel": MessageLookupByLibrary.simpleMessage("Account"),
    "accountPasswordHide": MessageLookupByLibrary.simpleMessage(
      "Hide password",
    ),
    "accountPasswordShow": MessageLookupByLibrary.simpleMessage(
      "Show password",
    ),
    "accountRetryRoles": MessageLookupByLibrary.simpleMessage(
      "Retry loading roles",
    ),
    "achievement": MessageLookupByLibrary.simpleMessage("Achievement"),
    "achievementTitle": MessageLookupByLibrary.simpleMessage("Achievement"),
    "achievements": MessageLookupByLibrary.simpleMessage("Achievements"),
    "activeStatus": MessageLookupByLibrary.simpleMessage("Active"),
    "activityHistory": MessageLookupByLibrary.simpleMessage("Activity history"),
    "activityHistoryHint": MessageLookupByLibrary.simpleMessage(
      "View all account-related actions",
    ),
    "add": MessageLookupByLibrary.simpleMessage("Add"),
    "addButton": MessageLookupByLibrary.simpleMessage("Add"),
    "addEducation": MessageLookupByLibrary.simpleMessage("Add education"),
    "addExperience": MessageLookupByLibrary.simpleMessage("Add experience"),
    "addItem": MessageLookupByLibrary.simpleMessage("Add item"),
    "addProfile": MessageLookupByLibrary.simpleMessage("Add profile"),
    "addProject": MessageLookupByLibrary.simpleMessage("Add project"),
    "addRoleError": MessageLookupByLibrary.simpleMessage(
      "Error: Cannot add role",
    ),
    "addRoleSuccess": m24,
    "addSkill": MessageLookupByLibrary.simpleMessage("Add skill"),
    "addToLinkedIn": MessageLookupByLibrary.simpleMessage("Add to\nLinkedIn"),
    "advanced": MessageLookupByLibrary.simpleMessage("Advanced"),
    "agreeToTerms": MessageLookupByLibrary.simpleMessage("I agree to the"),
    "all": MessageLookupByLibrary.simpleMessage("All"),
    "allBadges": MessageLookupByLibrary.simpleMessage("All Badges"),
    "allObjectivesCompleted": MessageLookupByLibrary.simpleMessage(
      "All objectives completed",
    ),
    "alreadyHaveAccount": MessageLookupByLibrary.simpleMessage(
      "Already have an account?",
    ),
    "and": MessageLookupByLibrary.simpleMessage("and"),
    "apoapsis": MessageLookupByLibrary.simpleMessage("Apoapsis"),
    "appTitle": MessageLookupByLibrary.simpleMessage("ForteX"),
    "appearanceSettingsItem": MessageLookupByLibrary.simpleMessage(
      "Appearance",
    ),
    "appearanceSettingsItemDescription": MessageLookupByLibrary.simpleMessage(
      "Dark theme dynamic color, languages",
    ),
    "appearanceTitle": MessageLookupByLibrary.simpleMessage("Appearance"),
    "apply": MessageLookupByLibrary.simpleMessage("Apply"),
    "article": MessageLookupByLibrary.simpleMessage("Article"),
    "authAddProfileAllRolesMessage": MessageLookupByLibrary.simpleMessage(
      "There are no other roles to add to your account",
    ),
    "authAddProfileAllRolesTitle": MessageLookupByLibrary.simpleMessage(
      "You already have all roles",
    ),
    "authAddProfileAvailableSection": MessageLookupByLibrary.simpleMessage(
      "AVAILABLE ROLES",
    ),
    "authAddProfileExistingSection": MessageLookupByLibrary.simpleMessage(
      "YOUR ROLES",
    ),
    "authAddProfileHeaderSubtitle": MessageLookupByLibrary.simpleMessage(
      "The new role will be added to your account",
    ),
    "authAddProfileHeaderTitle": MessageLookupByLibrary.simpleMessage(
      "Choose a role to add",
    ),
    "authAddProfileLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load data. Please try again.",
    ),
    "authCapDefaultAccess": MessageLookupByLibrary.simpleMessage(
      "Appropriate access rights",
    ),
    "authCapDefaultWorkspace": MessageLookupByLibrary.simpleMessage(
      "Your own workspace",
    ),
    "authCapOrgClasses": MessageLookupByLibrary.simpleMessage(
      "Manage courses, classes and schedules",
    ),
    "authCapOrgContracts": MessageLookupByLibrary.simpleMessage(
      "Contracts and timesheets",
    ),
    "authCapOrgFinance": MessageLookupByLibrary.simpleMessage(
      "Track finance and platform fees",
    ),
    "authCapOrgManage": MessageLookupByLibrary.simpleMessage(
      "Manage the organization",
    ),
    "authCapOrgReports": MessageLookupByLibrary.simpleMessage(
      "Reports and statistics",
    ),
    "authCapOrgStaff": MessageLookupByLibrary.simpleMessage("Manage staff"),
    "authCapOrgStudents": MessageLookupByLibrary.simpleMessage(
      "Manage students, approve absences",
    ),
    "authCapParentProgress": MessageLookupByLibrary.simpleMessage(
      "Follow learning progress",
    ),
    "authCapParentReports": MessageLookupByLibrary.simpleMessage(
      "Get notifications and reports",
    ),
    "authCapParentTeachers": MessageLookupByLibrary.simpleMessage(
      "Connect with teachers",
    ),
    "authCapStudentAnywhere": MessageLookupByLibrary.simpleMessage(
      "Learn anytime, anywhere",
    ),
    "authCapStudentProgress": MessageLookupByLibrary.simpleMessage(
      "Track your own progress",
    ),
    "authCapStudentTests": MessageLookupByLibrary.simpleMessage(
      "Do exercises and tests",
    ),
    "authCapTeacherClasses": MessageLookupByLibrary.simpleMessage(
      "Manage classes easily",
    ),
    "authCapTeacherLessons": MessageLookupByLibrary.simpleMessage(
      "Create and assign lessons",
    ),
    "authCapTeacherResults": MessageLookupByLibrary.simpleMessage(
      "Track student results",
    ),
    "authChangePasswordRevokeOthers": MessageLookupByLibrary.simpleMessage(
      "Sign out of other devices",
    ),
    "authChangePasswordRevokeOthersHint": MessageLookupByLibrary.simpleMessage(
      "All other sign-in sessions will be signed out",
    ),
    "authContinue": MessageLookupByLibrary.simpleMessage("Continue"),
    "authDeviceDaysAgo": m25,
    "authDeviceHoursAgo": m26,
    "authDeviceJustNow": MessageLookupByLibrary.simpleMessage("Just now"),
    "authDeviceMinutesAgo": m27,
    "authDeviceNoInfo": MessageLookupByLibrary.simpleMessage("No information"),
    "authDeviceYesterday": MessageLookupByLibrary.simpleMessage("Yesterday"),
    "authEditProfileEmailVerified": MessageLookupByLibrary.simpleMessage(
      "Verified",
    ),
    "authErrorTryAgain": MessageLookupByLibrary.simpleMessage(
      "Something went wrong. Please try again.",
    ),
    "authFullNameRequired": MessageLookupByLibrary.simpleMessage(
      "Please enter your full name",
    ),
    "authFullNameTooShort": MessageLookupByLibrary.simpleMessage(
      "Full name must be at least 2 characters",
    ),
    "authInvalidSessionRole": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t determine the account\'s role.",
    ),
    "authLinkedAccountLink": MessageLookupByLibrary.simpleMessage("Link"),
    "authLinkedAccountLinked": MessageLookupByLibrary.simpleMessage("Linked"),
    "authLinkedAccountNotLinked": MessageLookupByLibrary.simpleMessage(
      "Not linked",
    ),
    "authLinkedAccountUnlink": MessageLookupByLibrary.simpleMessage("Unlink"),
    "authLoginFailedGeneric": MessageLookupByLibrary.simpleMessage(
      "Something went wrong while signing in",
    ),
    "authLoginIncomplete": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t complete sign-in, please try again",
    ),
    "authOAuthErrorAccessDenied": MessageLookupByLibrary.simpleMessage(
      "Sign-in was cancelled.",
    ),
    "authOAuthErrorAccountDisabled": MessageLookupByLibrary.simpleMessage(
      "This account has been disabled. Please contact support.",
    ),
    "authOAuthErrorAccountLocked": MessageLookupByLibrary.simpleMessage(
      "This account has been locked.",
    ),
    "authOAuthErrorAccountNotVerified": MessageLookupByLibrary.simpleMessage(
      "This email already has an account that isn\'t verified. Please sign in with your password first.",
    ),
    "authOAuthErrorBrowserUnavailable": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t open the browser to sign in.",
    ),
    "authOAuthErrorEmailRequired": MessageLookupByLibrary.simpleMessage(
      "Your social account has no email address. Please use another sign-in method.",
    ),
    "authOAuthErrorEmailUnverified": MessageLookupByLibrary.simpleMessage(
      "The email on your social account isn\'t verified yet.",
    ),
    "authOAuthErrorGeneric": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t sign in with your social account. Please try again.",
    ),
    "authOAuthErrorInvalidGrant": MessageLookupByLibrary.simpleMessage(
      "This sign-in attempt has expired. Please sign in again.",
    ),
    "authOAuthErrorInvalidRequest": MessageLookupByLibrary.simpleMessage(
      "The sign-in request was invalid. Please try again.",
    ),
    "authOAuthErrorInvalidState": MessageLookupByLibrary.simpleMessage(
      "Your sign-in session expired. Please try again.",
    ),
    "authOAuthErrorLinkUnsupported": MessageLookupByLibrary.simpleMessage(
      "Linking accounts this way isn\'t supported yet.",
    ),
    "authOAuthErrorProvider": MessageLookupByLibrary.simpleMessage(
      "We couldn\'t reach the sign-in provider. Please try again later.",
    ),
    "authOAuthErrorRateLimited": MessageLookupByLibrary.simpleMessage(
      "Too many attempts. Please wait a moment and try again.",
    ),
    "authOAuthErrorServer": MessageLookupByLibrary.simpleMessage(
      "Something went wrong on our side. Please try again later.",
    ),
    "authOAuthErrorUnsupportedProvider": MessageLookupByLibrary.simpleMessage(
      "This sign-in method isn\'t supported.",
    ),
    "authOAuthFailed": m28,
    "authOAuthProductionOnly": m29,
    "authOrgRoleUnsupported": MessageLookupByLibrary.simpleMessage(
      "Organization roles are not supported in the mobile app yet. Please use the web version or sign in again to choose another role.",
    ),
    "authOtpExpiresIn": m30,
    "authPhoneInvalidLength": MessageLookupByLibrary.simpleMessage(
      "Phone number must have 10-11 digits",
    ),
    "authRoleAdded": m31,
    "authRoleAdmin": MessageLookupByLibrary.simpleMessage("Administrator"),
    "authRoleAdminDescription": MessageLookupByLibrary.simpleMessage(
      "System administration",
    ),
    "authRoleLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load the list of roles",
    ),
    "authRoleOrgAcademic": MessageLookupByLibrary.simpleMessage(
      "Academic staff",
    ),
    "authRoleOrgAcademicDescription": MessageLookupByLibrary.simpleMessage(
      "Courses, classes, schedules and students of the organization",
    ),
    "authRoleOrgAccountant": MessageLookupByLibrary.simpleMessage("Accountant"),
    "authRoleOrgAccountantDescription": MessageLookupByLibrary.simpleMessage(
      "The organization\'s finance, platform fees and reports",
    ),
    "authRoleOrgAdmin": MessageLookupByLibrary.simpleMessage(
      "Organization admin",
    ),
    "authRoleOrgAdminDescription": MessageLookupByLibrary.simpleMessage(
      "Run the organization alongside the owner",
    ),
    "authRoleOrgOwner": MessageLookupByLibrary.simpleMessage(
      "Organization owner",
    ),
    "authRoleOrgOwnerDescription": MessageLookupByLibrary.simpleMessage(
      "Manage your education organization",
    ),
    "authRoleParentDescription": MessageLookupByLibrary.simpleMessage(
      "Follow your child\'s learning results",
    ),
    "authRoleRegistrationEmpty": MessageLookupByLibrary.simpleMessage(
      "No roles are available to register.",
    ),
    "authRoleRegistrationSubtitle": MessageLookupByLibrary.simpleMessage(
      "Your account doesn\'t have a role yet. Choose one to get started.",
    ),
    "authRoleRegistrationTitle": MessageLookupByLibrary.simpleMessage(
      "Choose your role",
    ),
    "authRoleSelectFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t select the role, please try again",
    ),
    "authRoleSessionExpired": MessageLookupByLibrary.simpleMessage(
      "Your session has expired. Please sign in again to choose a role.",
    ),
    "authRoleStudentDescription": MessageLookupByLibrary.simpleMessage(
      "Study, practice tests and track progress",
    ),
    "authRoleTeacherDescription": MessageLookupByLibrary.simpleMessage(
      "Create courses, manage students",
    ),
    "authSelectRoleListSubtitle": MessageLookupByLibrary.simpleMessage(
      "How will you use ForteX?",
    ),
    "authSelectRoleProfileMismatch": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t determine the profile for the selected role, please sign in again",
    ),
    "authSignInWithAnotherAccount": MessageLookupByLibrary.simpleMessage(
      "Sign in with another account",
    ),
    "authSwitchRoleMissingInfo": MessageLookupByLibrary.simpleMessage(
      "Can\'t switch role: missing role information",
    ),
    "authTeacherApplicantDescription": MessageLookupByLibrary.simpleMessage(
      "Submit a teacher application and wait for admin approval",
    ),
    "authTeacherApplicantLabel": MessageLookupByLibrary.simpleMessage(
      "Apply to become a teacher",
    ),
    "authValidatorDefaultField": MessageLookupByLibrary.simpleMessage(
      "the information",
    ),
    "authValidatorEmailRequired": MessageLookupByLibrary.simpleMessage(
      "Please enter your email",
    ),
    "authValidatorFieldRequired": m32,
    "authValidatorOtpLength": MessageLookupByLibrary.simpleMessage(
      "OTP code must be 6 digits",
    ),
    "authValidatorOtpRequired": MessageLookupByLibrary.simpleMessage(
      "Please enter the OTP code",
    ),
    "authValidatorPasswordMinLength": MessageLookupByLibrary.simpleMessage(
      "Password must be at least 8 characters",
    ),
    "authValidatorPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "Please enter your password",
    ),
    "authValidatorUsernameMinLength": MessageLookupByLibrary.simpleMessage(
      "Username must be at least 3 characters",
    ),
    "authValidatorUsernameRequired": MessageLookupByLibrary.simpleMessage(
      "Please enter a username",
    ),
    "authWrongOldPassword": MessageLookupByLibrary.simpleMessage(
      "Current password is incorrect",
    ),
    "badges": MessageLookupByLibrary.simpleMessage("Badges"),
    "badgesEarned": m33,
    "basic": MessageLookupByLibrary.simpleMessage("Basic"),
    "bioHint": MessageLookupByLibrary.simpleMessage(
      "Tell us about yourself...",
    ),
    "bioLabel": MessageLookupByLibrary.simpleMessage("Bio"),
    "blockLabel": m34,
    "borderRadiusButtonTitle": MessageLookupByLibrary.simpleMessage(
      "BorderRadius",
    ),
    "borderSideButtonTitle": MessageLookupByLibrary.simpleMessage("BorderSide"),
    "business": MessageLookupByLibrary.simpleMessage("Business"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cannotLink": m35,
    "cannotLoginWith": m36,
    "cannotOpenBrowser": MessageLookupByLibrary.simpleMessage(
      "Cannot open browser",
    ),
    "category": MessageLookupByLibrary.simpleMessage("Category"),
    "categoryLabel": MessageLookupByLibrary.simpleMessage("Category"),
    "certificate": MessageLookupByLibrary.simpleMessage("Certificate"),
    "certificateConfirm": MessageLookupByLibrary.simpleMessage(
      "This certificate confirms you have completed the course and mastered the fundamentals.",
    ),
    "certificateDetail": MessageLookupByLibrary.simpleMessage(
      "Certificate Detail",
    ),
    "certificateIssueError": m37,
    "certificatePdfLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t get the certificate file, please try again",
    ),
    "certificatePdfPreparing": MessageLookupByLibrary.simpleMessage(
      "The certificate PDF is being prepared, please try again in a few minutes",
    ),
    "certificatesEarned": m38,
    "changePassword": MessageLookupByLibrary.simpleMessage("Change Password"),
    "changePasswordButton": MessageLookupByLibrary.simpleMessage(
      "Change Password",
    ),
    "changePasswordHint": MessageLookupByLibrary.simpleMessage(
      "Use a strong password you don\'t use elsewhere",
    ),
    "changePasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Change Password",
    ),
    "changePhoto": MessageLookupByLibrary.simpleMessage("Change photo"),
    "children": MessageLookupByLibrary.simpleMessage("Children"),
    "chooseFromGallery": MessageLookupByLibrary.simpleMessage(
      "Choose from gallery",
    ),
    "chooseProfileSubtitle": MessageLookupByLibrary.simpleMessage(
      "You have multiple profiles. Choose one to continue.",
    ),
    "chooseProfileTitle": MessageLookupByLibrary.simpleMessage(
      "Choose profile",
    ),
    "classes": MessageLookupByLibrary.simpleMessage("Classes"),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "commonDefaultUserName": MessageLookupByLibrary.simpleMessage("You"),
    "commonNoData": MessageLookupByLibrary.simpleMessage("No data"),
    "company": MessageLookupByLibrary.simpleMessage("Company"),
    "companyHint": MessageLookupByLibrary.simpleMessage(
      "E.g: Google, Vela Studio...",
    ),
    "completed": MessageLookupByLibrary.simpleMessage("Completed"),
    "completedLessons": MessageLookupByLibrary.simpleMessage(
      "Completed Lessons",
    ),
    "completionDate": MessageLookupByLibrary.simpleMessage("Completion Date"),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "confirmPasswordHint": MessageLookupByLibrary.simpleMessage(
      "Re-enter password",
    ),
    "confirmPasswordLabel": MessageLookupByLibrary.simpleMessage(
      "Confirm Password",
    ),
    "contact": MessageLookupByLibrary.simpleMessage("Contact"),
    "contactSupport": MessageLookupByLibrary.simpleMessage("Contact support"),
    "continueLearning": MessageLookupByLibrary.simpleMessage(
      "Continue Learning",
    ),
    "continueWithRole": m39,
    "copyLink": MessageLookupByLibrary.simpleMessage("Copy Link"),
    "copyPortfolioLink": MessageLookupByLibrary.simpleMessage(
      "Copy portfolio link",
    ),
    "coreSerial": MessageLookupByLibrary.simpleMessage("Core Serial"),
    "core_filter_search_hint": MessageLookupByLibrary.simpleMessage(
      "Search cores or missions...",
    ),
    "core_filter_status_active": MessageLookupByLibrary.simpleMessage("Active"),
    "core_filter_status_all": MessageLookupByLibrary.simpleMessage("All"),
    "core_filter_status_inactive": MessageLookupByLibrary.simpleMessage(
      "Inactive",
    ),
    "core_filter_status_lost": MessageLookupByLibrary.simpleMessage("Lost"),
    "core_filter_status_unknown": MessageLookupByLibrary.simpleMessage(
      "Unknown",
    ),
    "core_status_active": MessageLookupByLibrary.simpleMessage("active"),
    "core_status_inactive": MessageLookupByLibrary.simpleMessage("inactive"),
    "core_status_lost": MessageLookupByLibrary.simpleMessage("lost"),
    "core_status_unknown": MessageLookupByLibrary.simpleMessage("unknown"),
    "coresLabel": MessageLookupByLibrary.simpleMessage("Cores"),
    "course": MessageLookupByLibrary.simpleMessage("Course"),
    "courseDeliveryCohort": MessageLookupByLibrary.simpleMessage("Class-based"),
    "courseDeliverySelfPaced": MessageLookupByLibrary.simpleMessage(
      "Self-paced",
    ),
    "courseEnrollNoOpenClass": MessageLookupByLibrary.simpleMessage(
      "This course has no open class yet. Turn on \"Notify me when a class opens\" to get notified.",
    ),
    "courseInfo": MessageLookupByLibrary.simpleMessage("Course Information"),
    "courseIntakeAlreadyEnrolled": MessageLookupByLibrary.simpleMessage(
      "You are already enrolled in this course",
    ),
    "courseIntakeCourseUnavailable": MessageLookupByLibrary.simpleMessage(
      "This course is no longer available",
    ),
    "courseIntakeHasOpenClass": MessageLookupByLibrary.simpleMessage(
      "A class is now open, you can enroll now",
    ),
    "courseIntakeLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load class opening notification status",
    ),
    "courseIntakeNotCohort": MessageLookupByLibrary.simpleMessage(
      "This course is not class-based",
    ),
    "courseIntakeNotifyTitle": MessageLookupByLibrary.simpleMessage(
      "Notify me when a class opens",
    ),
    "courseIntakeSubscribed": MessageLookupByLibrary.simpleMessage(
      "You will be notified when a class opens",
    ),
    "courseIntakeUnsubscribed": MessageLookupByLibrary.simpleMessage(
      "Class opening notifications turned off",
    ),
    "courseIntakeUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t update class opening notifications, please try again",
    ),
    "courseLoadError": MessageLookupByLibrary.simpleMessage(
      "Cannot load course",
    ),
    "courseNoOpenClassHeadline": MessageLookupByLibrary.simpleMessage(
      "No open class yet",
    ),
    "courseNoOpenClassSubtitle": MessageLookupByLibrary.simpleMessage(
      "This class-based course has no class with open seats yet.",
    ),
    "courseSaved": MessageLookupByLibrary.simpleMessage("Course saved"),
    "courseUnsaved": MessageLookupByLibrary.simpleMessage(
      "Course removed from saved",
    ),
    "courses": MessageLookupByLibrary.simpleMessage("Courses"),
    "coursesAndStudents": m40,
    "creatingPdf": MessageLookupByLibrary.simpleMessage("Creating PDF..."),
    "currentPasswordLabel": MessageLookupByLibrary.simpleMessage(
      "Current Password",
    ),
    "currentSpeed": MessageLookupByLibrary.simpleMessage("Current Speed"),
    "customers": MessageLookupByLibrary.simpleMessage("Customers"),
    "customizeNotifications": MessageLookupByLibrary.simpleMessage(
      "Customize your notifications",
    ),
    "customizePortfolio": MessageLookupByLibrary.simpleMessage(
      "Customize portfolio",
    ),
    "darkGoldThemeTitle": MessageLookupByLibrary.simpleMessage("Dark Gold"),
    "darkMintThemeTitle": MessageLookupByLibrary.simpleMessage("Dark Mint"),
    "darkThemeFollowSystemSettingsItemTitle":
        MessageLookupByLibrary.simpleMessage("System default"),
    "darkThemeOffSettingsItemTitle": MessageLookupByLibrary.simpleMessage(
      "Light",
    ),
    "darkThemeOnSettingsItemTitle": MessageLookupByLibrary.simpleMessage(
      "Dark",
    ),
    "darkThemeSettingsItemTitle": MessageLookupByLibrary.simpleMessage(
      "Theme mode",
    ),
    "darkThemeTitle": MessageLookupByLibrary.simpleMessage("Dark Theme"),
    "dateOfBirthLabel": MessageLookupByLibrary.simpleMessage("Date of Birth"),
    "daysFromTodayTitle": m0,
    "daysLearned": m41,
    "daysSinceTodayTitle": m1,
    "deleteAccount": MessageLookupByLibrary.simpleMessage("Delete Account"),
    "design": MessageLookupByLibrary.simpleMessage("Design"),
    "details": MessageLookupByLibrary.simpleMessage("Details"),
    "devices": MessageLookupByLibrary.simpleMessage("Logged In Devices"),
    "diameterLabel": MessageLookupByLibrary.simpleMessage("Diameter"),
    "disabledButtonTitle": MessageLookupByLibrary.simpleMessage("Disabled"),
    "disabledRoundedButtonTitle": MessageLookupByLibrary.simpleMessage(
      "Disabled Rounded",
    ),
    "disabledWithIconButtonTitle": MessageLookupByLibrary.simpleMessage(
      "Disabled With Icon",
    ),
    "done": MessageLookupByLibrary.simpleMessage("Done"),
    "dontHaveAccount": MessageLookupByLibrary.simpleMessage(
      "Don\'t have an account?",
    ),
    "download": MessageLookupByLibrary.simpleMessage("Download"),
    "downloadCourseMaterial": MessageLookupByLibrary.simpleMessage(
      "Download course materials",
    ),
    "downloadPdf": MessageLookupByLibrary.simpleMessage("Download PDF"),
    "downloadPortfolioPdf": MessageLookupByLibrary.simpleMessage(
      "Download portfolio as PDF",
    ),
    "dragToReorder": MessageLookupByLibrary.simpleMessage(
      "Drag to reorder sections",
    ),
    "drawerBookmarks": MessageLookupByLibrary.simpleMessage("Saved"),
    "drawerCloseMenu": MessageLookupByLibrary.simpleMessage("Close menu"),
    "drawerGroupCommunity": MessageLookupByLibrary.simpleMessage("Community"),
    "drawerGroupCompete": MessageLookupByLibrary.simpleMessage("Compete"),
    "drawerGroupOther": MessageLookupByLibrary.simpleMessage("More"),
    "drawerGroupStudy": MessageLookupByLibrary.simpleMessage("Learning"),
    "drawerGroupWallet": MessageLookupByLibrary.simpleMessage("Wallet"),
    "drawerHelp": MessageLookupByLibrary.simpleMessage("Help"),
    "drawerLogout": MessageLookupByLibrary.simpleMessage("Sign out"),
    "drawerNotifications": MessageLookupByLibrary.simpleMessage(
      "Notifications",
    ),
    "drawerSearch": MessageLookupByLibrary.simpleMessage("Search"),
    "drawerSettings": MessageLookupByLibrary.simpleMessage("Settings"),
    "duration": MessageLookupByLibrary.simpleMessage("Duration"),
    "dynamicColorSettingsItemDescription": MessageLookupByLibrary.simpleMessage(
      "Adapt app colors to your wallpaper",
    ),
    "dynamicColorSettingsItemTitle": MessageLookupByLibrary.simpleMessage(
      "Use dynamic colors",
    ),
    "earned": MessageLookupByLibrary.simpleMessage("Earned"),
    "earthDistance": MessageLookupByLibrary.simpleMessage("Earth Distance"),
    "eccentricity": MessageLookupByLibrary.simpleMessage("Eccentricity"),
    "editCover": MessageLookupByLibrary.simpleMessage("Edit Cover"),
    "editIntroduction": MessageLookupByLibrary.simpleMessage(
      "Edit introduction",
    ),
    "editPortfolio": MessageLookupByLibrary.simpleMessage("Edit"),
    "editProfile": MessageLookupByLibrary.simpleMessage("Edit Profile"),
    "education": MessageLookupByLibrary.simpleMessage("Education"),
    "emailHint": MessageLookupByLibrary.simpleMessage("Enter your email"),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Email"),
    "emailsTitle": MessageLookupByLibrary.simpleMessage("Emails"),
    "emptyList": MessageLookupByLibrary.simpleMessage("Empty list"),
    "enabledButtonTitle": MessageLookupByLibrary.simpleMessage("Enabled"),
    "engineDetails": MessageLookupByLibrary.simpleMessage("Engine Details"),
    "enrollNow": MessageLookupByLibrary.simpleMessage("Enroll Now"),
    "enrollmentDeveloping": MessageLookupByLibrary.simpleMessage(
      "Enrollment feature is under development",
    ),
    "error": MessageLookupByLibrary.simpleMessage("Error"),
    "errorGeneric": m42,
    "errorInvalidEmail": MessageLookupByLibrary.simpleMessage(
      "Invalid email address",
    ),
    "errorInvalidOtp": MessageLookupByLibrary.simpleMessage("Invalid OTP code"),
    "errorLoadingCores": MessageLookupByLibrary.simpleMessage(
      "Error loading cores",
    ),
    "errorNetworkBadCertificate": MessageLookupByLibrary.simpleMessage(
      "The connection certificate is invalid.",
    ),
    "errorNetworkError": MessageLookupByLibrary.simpleMessage(
      "Network connection error",
    ),
    "errorNetworkTimeout": MessageLookupByLibrary.simpleMessage(
      "The connection is too slow, please try again.",
    ),
    "errorPasswordMismatch": MessageLookupByLibrary.simpleMessage(
      "Passwords do not match",
    ),
    "errorPasswordTooShort": MessageLookupByLibrary.simpleMessage(
      "Password must be at least 8 characters",
    ),
    "errorRequired": MessageLookupByLibrary.simpleMessage(
      "This field is required",
    ),
    "errorUnknown": MessageLookupByLibrary.simpleMessage("An error occurred"),
    "everyoneCanView": MessageLookupByLibrary.simpleMessage(
      "Everyone can view",
    ),
    "exerciseCompletion": m43,
    "exerciseDoExercise": MessageLookupByLibrary.simpleMessage("Do exercise"),
    "exerciseDoOnWeb": MessageLookupByLibrary.simpleMessage("Do on web"),
    "exerciseMinutes": m44,
    "exercisePoints": m45,
    "exerciseSubmit": MessageLookupByLibrary.simpleMessage("Submit"),
    "exerciseUnlimited": MessageLookupByLibrary.simpleMessage("Unlimited"),
    "exerciseViewScore": MessageLookupByLibrary.simpleMessage("View score"),
    "experience": MessageLookupByLibrary.simpleMessage("Experience"),
    "experimentalThemeTitle": MessageLookupByLibrary.simpleMessage(
      "Experimental Theme",
    ),
    "faqAndSupport": MessageLookupByLibrary.simpleMessage("FAQ and support"),
    "featureDeveloping": MessageLookupByLibrary.simpleMessage(
      "Feature is under development",
    ),
    "featuredCourses": MessageLookupByLibrary.simpleMessage("Featured Courses"),
    "featuredProjects": MessageLookupByLibrary.simpleMessage(
      "Featured Projects",
    ),
    "filter": MessageLookupByLibrary.simpleMessage("Filter"),
    "firstLaunch": MessageLookupByLibrary.simpleMessage("First Launch"),
    "firstStage": MessageLookupByLibrary.simpleMessage("🚀 First Stage"),
    "flight": MessageLookupByLibrary.simpleMessage("Flight"),
    "flightNumber": m2,
    "followers": MessageLookupByLibrary.simpleMessage("Followers"),
    "forgotPassword": MessageLookupByLibrary.simpleMessage("Forgot password?"),
    "forgotPasswordSubtitle": MessageLookupByLibrary.simpleMessage(
      "Enter email to receive recovery code",
    ),
    "forgotPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Forgot Password",
    ),
    "freeCourse": MessageLookupByLibrary.simpleMessage("Free"),
    "fullName": MessageLookupByLibrary.simpleMessage("Full name"),
    "fullNameHint": MessageLookupByLibrary.simpleMessage(
      "Enter your full name",
    ),
    "fullNameLabel": MessageLookupByLibrary.simpleMessage("Full Name"),
    "general": MessageLookupByLibrary.simpleMessage("General"),
    "goBack": MessageLookupByLibrary.simpleMessage("Go back"),
    "goodAfternoon": MessageLookupByLibrary.simpleMessage("Good afternoon"),
    "goodEvening": MessageLookupByLibrary.simpleMessage("Good evening"),
    "goodMorning": MessageLookupByLibrary.simpleMessage("Good morning"),
    "gridFins": MessageLookupByLibrary.simpleMessage("Grid Fins"),
    "habit": MessageLookupByLibrary.simpleMessage("Habit"),
    "heightLabel": MessageLookupByLibrary.simpleMessage("Height"),
    "helpCenter": MessageLookupByLibrary.simpleMessage("Help center"),
    "helpCenterQuestion": MessageLookupByLibrary.simpleMessage(
      "How can we help you?",
    ),
    "helpCenterTitle": MessageLookupByLibrary.simpleMessage("Help center"),
    "helpContactSupport": MessageLookupByLibrary.simpleMessage(
      "Contact support",
    ),
    "helpEmail": MessageLookupByLibrary.simpleMessage("Email"),
    "helpFaq": MessageLookupByLibrary.simpleMessage(
      "Frequently asked questions",
    ),
    "helpFaqForgotPassword": MessageLookupByLibrary.simpleMessage(
      "I forgot my password, what should I do?",
    ),
    "helpFaqForgotPasswordAnswer": MessageLookupByLibrary.simpleMessage(
      "On the login screen, tap \'Forgot password\' and follow the instructions to reset your password via email.",
    ),
    "helpFaqPasswordChange": MessageLookupByLibrary.simpleMessage(
      "How to change password?",
    ),
    "helpFaqPasswordChangeAnswer": MessageLookupByLibrary.simpleMessage(
      "Go to Account > Password & Security > Change Password to update your password.",
    ),
    "helpFaqRefund": MessageLookupByLibrary.simpleMessage(
      "I want a refund for a course?",
    ),
    "helpFaqRefundAnswer": MessageLookupByLibrary.simpleMessage(
      "Contact us via email or hotline within 7 days of purchase for refund support.",
    ),
    "helpFaqViewCertificate": MessageLookupByLibrary.simpleMessage(
      "How to view earned certificates?",
    ),
    "helpFaqViewCertificateAnswer": MessageLookupByLibrary.simpleMessage(
      "Go to the Achievements tab to view all certificates you have earned.",
    ),
    "helpHotline": MessageLookupByLibrary.simpleMessage("Hotline"),
    "helpLiveChat": MessageLookupByLibrary.simpleMessage("Live chat"),
    "helpLiveChatResponse": MessageLookupByLibrary.simpleMessage(
      "Response within minutes",
    ),
    "iconAndPaddingButtonTitle": MessageLookupByLibrary.simpleMessage(
      "With Icon Padding",
    ),
    "iconButtonTitle": MessageLookupByLibrary.simpleMessage("With Icon"),
    "id": MessageLookupByLibrary.simpleMessage("ID"),
    "inProgress": MessageLookupByLibrary.simpleMessage("In Progress"),
    "inclination": MessageLookupByLibrary.simpleMessage("Inclination"),
    "instructor": MessageLookupByLibrary.simpleMessage("Instructor"),
    "interests": MessageLookupByLibrary.simpleMessage("Interests"),
    "introduction": MessageLookupByLibrary.simpleMessage("Introduction"),
    "itemDetailsTitle": MessageLookupByLibrary.simpleMessage("Item Details"),
    "itemTitle": m3,
    "itemsTitle": MessageLookupByLibrary.simpleMessage("Sample Items"),
    "jobDescription": MessageLookupByLibrary.simpleMessage("Job description"),
    "jobTitle": MessageLookupByLibrary.simpleMessage("Job title"),
    "jobTitleHint": MessageLookupByLibrary.simpleMessage("E.g: UI/UX Designer"),
    "joinedDate": MessageLookupByLibrary.simpleMessage("Joined Date"),
    "joinedOn": m46,
    "landing": MessageLookupByLibrary.simpleMessage("Landing"),
    "landingLegs": MessageLookupByLibrary.simpleMessage("Landing Legs"),
    "landingSuccess": MessageLookupByLibrary.simpleMessage("Landing Success"),
    "language": MessageLookupByLibrary.simpleMessage("Language"),
    "languageTitle": MessageLookupByLibrary.simpleMessage("Language"),
    "last7Days": MessageLookupByLibrary.simpleMessage("Last 7 days"),
    "launch": MessageLookupByLibrary.simpleMessage("Launch"),
    "launchInformation": MessageLookupByLibrary.simpleMessage(
      "Launch Information",
    ),
    "launchMass": MessageLookupByLibrary.simpleMessage("Launch Mass"),
    "launchSite": MessageLookupByLibrary.simpleMessage("Launch Site"),
    "launchVehicle": MessageLookupByLibrary.simpleMessage("Launch Vehicle"),
    "launched": m4,
    "launchedAt": m5,
    "launchesTitle": MessageLookupByLibrary.simpleMessage("Launches"),
    "learnMore": MessageLookupByLibrary.simpleMessage("Learn More"),
    "learning": MessageLookupByLibrary.simpleMessage("Learning"),
    "learningActivity": MessageLookupByLibrary.simpleMessage(
      "Learning Activity",
    ),
    "learningTrend": MessageLookupByLibrary.simpleMessage("Learning Trend"),
    "less": MessageLookupByLibrary.simpleMessage("Less"),
    "lessonCodeHistoryEmptyText": MessageLookupByLibrary.simpleMessage(
      "Your submissions for this exercise will show up here.",
    ),
    "lessonCodeHistoryError": MessageLookupByLibrary.simpleMessage("Error"),
    "lessonCodeHistoryPassRule": m47,
    "lessonCodeHistoryReopen": MessageLookupByLibrary.simpleMessage(
      "Reopen this code in the editor",
    ),
    "lessonCodeHistoryResult": MessageLookupByLibrary.simpleMessage("Result"),
    "lessonCodeHistoryResultValue": m48,
    "lessonCodeHistoryRunTime": MessageLookupByLibrary.simpleMessage(
      "Run time",
    ),
    "lessonCodeHistorySubmittedAt": MessageLookupByLibrary.simpleMessage(
      "Submitted",
    ),
    "lessonCompleted": MessageLookupByLibrary.simpleMessage("Completed"),
    "lessonCount": m49,
    "lessonInProgress": MessageLookupByLibrary.simpleMessage("In Progress"),
    "lessonLocked": MessageLookupByLibrary.simpleMessage("Locked"),
    "lessonNotStarted": MessageLookupByLibrary.simpleMessage("Not Started"),
    "lessonProgress": MessageLookupByLibrary.simpleMessage("Lesson Progress"),
    "lessonResumeFrom": m50,
    "lessonUnlockError": MessageLookupByLibrary.simpleMessage(
      "You need to complete the previous lesson to unlock this one",
    ),
    "lessonWatched": MessageLookupByLibrary.simpleMessage("Watched"),
    "lessonWatchedPercent": m51,
    "lessons": MessageLookupByLibrary.simpleMessage("lessons"),
    "lessonsCompleted": m52,
    "level": MessageLookupByLibrary.simpleMessage("Level"),
    "lightGoldThemeTitle": MessageLookupByLibrary.simpleMessage("Light Gold"),
    "lightMintThemeTitle": MessageLookupByLibrary.simpleMessage("Light Mint"),
    "lightThemeTitle": MessageLookupByLibrary.simpleMessage("Light Theme"),
    "linkCopied": MessageLookupByLibrary.simpleMessage("Link copied"),
    "linkCopiedToShare": MessageLookupByLibrary.simpleMessage(
      "Link copied for sharing",
    ),
    "linkOnlyPortfolio": MessageLookupByLibrary.simpleMessage(
      "People with link",
    ),
    "linkOnlyProduction": m53,
    "linkWith": m54,
    "linkedAccounts": MessageLookupByLibrary.simpleMessage("Linked Accounts"),
    "linksResources": MessageLookupByLibrary.simpleMessage("Links & Resources"),
    "liveAiBusy": MessageLookupByLibrary.simpleMessage(
      "AI is busy with this session. Try again in a few minutes.",
    ),
    "liveAiCancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "liveAiContextTitle": MessageLookupByLibrary.simpleMessage(
      "Content AI is using",
    ),
    "liveAiEmptyHint": MessageLookupByLibrary.simpleMessage(
      "Ask about what the teacher just covered. AI follows this session\'s lecture and materials.",
    ),
    "liveAiFileEmpty": MessageLookupByLibrary.simpleMessage(
      "The file has no text.",
    ),
    "liveAiFileHint": MessageLookupByLibrary.simpleMessage(
      "Text PDF, DOCX, PPTX, TXT, MD · up to 3 MB",
    ),
    "liveAiFileTooLarge": MessageLookupByLibrary.simpleMessage(
      "The file is larger than 3 MB.",
    ),
    "liveAiFileType": MessageLookupByLibrary.simpleMessage(
      "Only PDF, DOCX, PPTX, TXT or MD files.",
    ),
    "liveAiFileUnreadable": m55,
    "liveAiFileUnreadableTitle": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t read text in the file",
    ),
    "liveAiFollowing": m56,
    "liveAiHostOnly": MessageLookupByLibrary.simpleMessage(
      "Only the room host can update AI content.",
    ),
    "liveAiHostTab": MessageLookupByLibrary.simpleMessage("AI"),
    "liveAiInputHint": MessageLookupByLibrary.simpleMessage(
      "Ask about the lecture…",
    ),
    "liveAiLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load AI status.",
    ),
    "liveAiMaterialsEarlier": MessageLookupByLibrary.simpleMessage(
      "Materials added earlier",
    ),
    "liveAiMaterialsEmpty": MessageLookupByLibrary.simpleMessage(
      "No materials yet. Add an outline or document so AI answers students closer to the lesson.",
    ),
    "liveAiMaterialsGiven": m57,
    "liveAiMaterialsLabel": MessageLookupByLibrary.simpleMessage("Materials"),
    "liveAiMaterialsNone": MessageLookupByLibrary.simpleMessage("None yet"),
    "liveAiMaterialsOnly": MessageLookupByLibrary.simpleMessage(
      "Teacher materials are available",
    ),
    "liveAiMaterialsReplaceHint": MessageLookupByLibrary.simpleMessage(
      "New materials replace the old ones.",
    ),
    "liveAiMaterialsSet": MessageLookupByLibrary.simpleMessage("Added"),
    "liveAiMaterialsValue": m58,
    "liveAiPaste": MessageLookupByLibrary.simpleMessage("Paste content"),
    "liveAiPasteCounter": m59,
    "liveAiPasteLabel": MessageLookupByLibrary.simpleMessage("Content"),
    "liveAiPasteSubmit": MessageLookupByLibrary.simpleMessage("Give to AI"),
    "liveAiPasteSubtitle": MessageLookupByLibrary.simpleMessage(
      "Outline, lecture notes, exercises…",
    ),
    "liveAiPasteTitle": MessageLookupByLibrary.simpleMessage(
      "Paste content for AI",
    ),
    "liveAiPasteTooLong": MessageLookupByLibrary.simpleMessage(
      "Up to 12,000 characters.",
    ),
    "liveAiPastedName": MessageLookupByLibrary.simpleMessage("Pasted content"),
    "liveAiQuestionInvalid": MessageLookupByLibrary.simpleMessage(
      "Questions must be 1 to 2000 characters.",
    ),
    "liveAiReading": MessageLookupByLibrary.simpleMessage(
      "Reading the live lecture…",
    ),
    "liveAiRefresh": MessageLookupByLibrary.simpleMessage(
      "Refresh lecture content",
    ),
    "liveAiRetry": MessageLookupByLibrary.simpleMessage("Retry"),
    "liveAiSaved": MessageLookupByLibrary.simpleMessage(
      "Materials given to AI",
    ),
    "liveAiSaving": MessageLookupByLibrary.simpleMessage("Giving to AI…"),
    "liveAiSuggestion1": MessageLookupByLibrary.simpleMessage(
      "Quickly summarize what the teacher just covered",
    ),
    "liveAiSuggestion2": MessageLookupByLibrary.simpleMessage(
      "Explain the last main point again with an example",
    ),
    "liveAiSuggestion3": MessageLookupByLibrary.simpleMessage(
      "Any common mistakes in the part just covered?",
    ),
    "liveAiSuggestionsTitle": MessageLookupByLibrary.simpleMessage(
      "Suggested questions",
    ),
    "liveAiSummaryTitle": MessageLookupByLibrary.simpleMessage(
      "This session is about",
    ),
    "liveAiTab": MessageLookupByLibrary.simpleMessage("Ask AI"),
    "liveAiTranscriptLabel": MessageLookupByLibrary.simpleMessage("Lecture"),
    "liveAiTranscriptNone": MessageLookupByLibrary.simpleMessage(
      "None yet (mic transcription is web only)",
    ),
    "liveAiTranscriptValue": m60,
    "liveAiTruncated": MessageLookupByLibrary.simpleMessage(
      "Long document: AI only uses the first 12,000 characters.",
    ),
    "liveAiUpload": MessageLookupByLibrary.simpleMessage("Upload file"),
    "liveAiWaiting": MessageLookupByLibrary.simpleMessage(
      "Waiting for the teacher to turn on transcription…",
    ),
    "liveAiWebOnlyBody": MessageLookupByLibrary.simpleMessage(
      "Mic transcription, preparing review questions and viewing quiz results.",
    ),
    "liveAiWebOnlyTitle": MessageLookupByLibrary.simpleMessage("Web only"),
    "liveAiWithMaterials": MessageLookupByLibrary.simpleMessage(
      "with materials",
    ),
    "locationHint": MessageLookupByLibrary.simpleMessage("E.g: Hanoi, Vietnam"),
    "locationLabel": MessageLookupByLibrary.simpleMessage("Location"),
    "loggedOutAllDevices": MessageLookupByLibrary.simpleMessage(
      "Logged out all devices",
    ),
    "login": MessageLookupByLibrary.simpleMessage("Login"),
    "loginButton": MessageLookupByLibrary.simpleMessage("Login"),
    "loginSection": MessageLookupByLibrary.simpleMessage("Login"),
    "loginSubtitle": MessageLookupByLibrary.simpleMessage("Welcome back"),
    "loginTitle": MessageLookupByLibrary.simpleMessage("Login"),
    "loginWithThisProfile": MessageLookupByLibrary.simpleMessage(
      "Login with this profile",
    ),
    "logout": MessageLookupByLibrary.simpleMessage("Logout"),
    "logoutAll": MessageLookupByLibrary.simpleMessage("Logout All"),
    "logoutAllDevices": MessageLookupByLibrary.simpleMessage(
      "Logout All Devices",
    ),
    "logoutAllDevicesContent": MessageLookupByLibrary.simpleMessage(
      "You will be logged out of all devices, including this one. You will need to log in again.",
    ),
    "logoutAllDevicesTitle": MessageLookupByLibrary.simpleMessage(
      "Logout all devices",
    ),
    "logoutConfirm": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to logout?",
    ),
    "longitude": MessageLookupByLibrary.simpleMessage("Longitude"),
    "manageLayout": MessageLookupByLibrary.simpleMessage("Manage layout"),
    "managePlanBilling": MessageLookupByLibrary.simpleMessage(
      "Manage your plan and billing",
    ),
    "managePrivacySettings": MessageLookupByLibrary.simpleMessage(
      "Manage your privacy settings",
    ),
    "manufacturer": MessageLookupByLibrary.simpleMessage("Manufacturer"),
    "marsDistance": MessageLookupByLibrary.simpleMessage("Mars Distance"),
    "mass": MessageLookupByLibrary.simpleMessage("Mass"),
    "massLabel": MessageLookupByLibrary.simpleMessage("Mass"),
    "messageInstructor": MessageLookupByLibrary.simpleMessage(
      "Message instructor",
    ),
    "millionKm": MessageLookupByLibrary.simpleMessage("million km"),
    "minuteCount": m61,
    "minutes": MessageLookupByLibrary.simpleMessage("min"),
    "missionDetails": MessageLookupByLibrary.simpleMessage("Mission Details"),
    "missionFailed": MessageLookupByLibrary.simpleMessage("Mission Failed"),
    "missionOverview": MessageLookupByLibrary.simpleMessage("Mission Overview"),
    "missionSuccess": MessageLookupByLibrary.simpleMessage("Mission Success"),
    "missionSuccessful": MessageLookupByLibrary.simpleMessage(
      "Mission Successful",
    ),
    "missionTimeline": MessageLookupByLibrary.simpleMessage("Mission Timeline"),
    "missionTitle": m6,
    "missions": m62,
    "more": MessageLookupByLibrary.simpleMessage("More"),
    "myPortfolio": MessageLookupByLibrary.simpleMessage("My Portfolio"),
    "na": MessageLookupByLibrary.simpleMessage("N/A"),
    "nationality": MessageLookupByLibrary.simpleMessage("Nationality"),
    "newBadge": MessageLookupByLibrary.simpleMessage("NEW"),
    "newPasswordHint": MessageLookupByLibrary.simpleMessage(
      "Enter new password",
    ),
    "newPasswordLabel": MessageLookupByLibrary.simpleMessage("New Password"),
    "newsScreen": MessageLookupByLibrary.simpleMessage("News"),
    "noCoresFound": m63,
    "noDetails": MessageLookupByLibrary.simpleMessage("No details available"),
    "noDevices": MessageLookupByLibrary.simpleMessage("No devices found"),
    "noRoleError": MessageLookupByLibrary.simpleMessage(
      "You don\'t have a role, please register",
    ),
    "notAvailable": MessageLookupByLibrary.simpleMessage("N/A"),
    "notEarned": MessageLookupByLibrary.simpleMessage("Not Earned"),
    "notUpdated": MessageLookupByLibrary.simpleMessage("Not updated"),
    "notificationDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "Could not delete notification",
    ),
    "notificationLabel": MessageLookupByLibrary.simpleMessage("Notifications"),
    "notificationMarkAllReadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not mark all as read",
    ),
    "notificationMarkReadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not mark as read",
    ),
    "notificationNotFound": MessageLookupByLibrary.simpleMessage(
      "This notification no longer exists",
    ),
    "notificationSessionExpired": MessageLookupByLibrary.simpleMessage(
      "Your session has expired",
    ),
    "notifications": MessageLookupByLibrary.simpleMessage("Notifications"),
    "numberLabel": MessageLookupByLibrary.simpleMessage("Number"),
    "objectivesCompleted": MessageLookupByLibrary.simpleMessage(
      "Objectives Completed",
    ),
    "objectivesNotMet": MessageLookupByLibrary.simpleMessage(
      "Mission objectives not met",
    ),
    "onboardingAiEngine": MessageLookupByLibrary.simpleMessage("AI Engine"),
    "onboardingAiEngineActive": MessageLookupByLibrary.simpleMessage("Active"),
    "onboardingLearnersLabel": MessageLookupByLibrary.simpleMessage(
      "Active learners",
    ),
    "onboardingMentorsLabel": MessageLookupByLibrary.simpleMessage(
      "Expert mentors",
    ),
    "onboardingPage1Highlight": MessageLookupByLibrary.simpleMessage(
      "every skill",
    ),
    "onboardingPage1Subtitle": MessageLookupByLibrary.simpleMessage(
      "Follow the right path and progress at your own pace.",
    ),
    "onboardingPage1Title": MessageLookupByLibrary.simpleMessage(
      "Master every skill",
    ),
    "onboardingPage2Highlight": MessageLookupByLibrary.simpleMessage("doing"),
    "onboardingPage2Subtitle": MessageLookupByLibrary.simpleMessage(
      "Turn knowledge into skills with exercises and real projects.",
    ),
    "onboardingPage2Title": MessageLookupByLibrary.simpleMessage(
      "Learn by doing",
    ),
    "onboardingPage3Highlight": MessageLookupByLibrary.simpleMessage(
      "together",
    ),
    "onboardingPage3Subtitle": MessageLookupByLibrary.simpleMessage(
      "Connect with a community of learners and instructors.",
    ),
    "onboardingPage3Title": MessageLookupByLibrary.simpleMessage(
      "Grow together",
    ),
    "onboardingSkip": MessageLookupByLibrary.simpleMessage("Skip"),
    "onboardingStartLearning": MessageLookupByLibrary.simpleMessage(
      "Start learning",
    ),
    "onlyWithLink": MessageLookupByLibrary.simpleMessage(
      "Only people with link can view",
    ),
    "onlyYouCanView": MessageLookupByLibrary.simpleMessage("Only you can view"),
    "openAll": MessageLookupByLibrary.simpleMessage("Open all"),
    "openMenu": MessageLookupByLibrary.simpleMessage("Open menu"),
    "options": MessageLookupByLibrary.simpleMessage("Options"),
    "orContinueWith": MessageLookupByLibrary.simpleMessage("Or continue with"),
    "orbit": MessageLookupByLibrary.simpleMessage("Orbit"),
    "orbitalParameters": MessageLookupByLibrary.simpleMessage(
      "Orbital Parameters",
    ),
    "orbitalPeriod": MessageLookupByLibrary.simpleMessage("Orbital Period"),
    "organizationProfile": MessageLookupByLibrary.simpleMessage(
      "Organization profile",
    ),
    "otpSubtitle": m64,
    "otpTitle": MessageLookupByLibrary.simpleMessage("OTP Verification"),
    "overallProgress": MessageLookupByLibrary.simpleMessage("Overall Progress"),
    "overview": MessageLookupByLibrary.simpleMessage("Overview"),
    "parentAbsenceFiledByChild": MessageLookupByLibrary.simpleMessage(
      "Sent by your child",
    ),
    "parentAbsenceFormNoteLabel": MessageLookupByLibrary.simpleMessage("Note"),
    "parentAbsenceFormSessionLabel": MessageLookupByLibrary.simpleMessage(
      "Class to miss",
    ),
    "parentAbsenceListTitle": MessageLookupByLibrary.simpleMessage(
      "Absence requests",
    ),
    "parentAbsenceReasonExam": MessageLookupByLibrary.simpleMessage("Exams"),
    "parentAbsenceReasonFamily": MessageLookupByLibrary.simpleMessage(
      "Family matters",
    ),
    "parentAbsenceReasonOther": MessageLookupByLibrary.simpleMessage("Other"),
    "parentAbsenceReasonSick": MessageLookupByLibrary.simpleMessage("Sick"),
    "parentAccountChildrenTitle": MessageLookupByLibrary.simpleMessage(
      "Your children",
    ),
    "parentAccountLinkedChildren": m65,
    "parentAccountManage": MessageLookupByLibrary.simpleMessage("Manage"),
    "parentAiActionContentLabel": MessageLookupByLibrary.simpleMessage(
      "Message",
    ),
    "parentAiActionDenied": MessageLookupByLibrary.simpleMessage(
      "You no longer have access to this",
    ),
    "parentAiActionEventAdd": MessageLookupByLibrary.simpleMessage("Add"),
    "parentAiActionEventDate": MessageLookupByLibrary.simpleMessage("Date"),
    "parentAiActionEventFrom": MessageLookupByLibrary.simpleMessage("From"),
    "parentAiActionEventInvalidTime": MessageLookupByLibrary.simpleMessage(
      "End time must be after start time",
    ),
    "parentAiActionEventName": MessageLookupByLibrary.simpleMessage("Title"),
    "parentAiActionEventNote": MessageLookupByLibrary.simpleMessage("Note"),
    "parentAiActionEventSubtitle": MessageLookupByLibrary.simpleMessage(
      "Only you can see this event.",
    ),
    "parentAiActionEventTitle": MessageLookupByLibrary.simpleMessage(
      "Add to personal calendar",
    ),
    "parentAiActionEventTo": MessageLookupByLibrary.simpleMessage("To"),
    "parentAiActionEventToast": MessageLookupByLibrary.simpleMessage(
      "Added to your calendar",
    ),
    "parentAiActionNoteMax": m66,
    "parentAiActionNoteTitle": MessageLookupByLibrary.simpleMessage(
      "Note for the teacher",
    ),
    "parentAiActionNoteToast": MessageLookupByLibrary.simpleMessage(
      "Note sent to the teacher",
    ),
    "parentAiActionProgressRevoked": MessageLookupByLibrary.simpleMessage(
      "Your child has turned off progress sharing",
    ),
    "parentAiActionSendToChild": MessageLookupByLibrary.simpleMessage(
      "Sent as a message to your child",
    ),
    "parentAiActionSendToTeacher": MessageLookupByLibrary.simpleMessage(
      "Sent as a message to the teacher",
    ),
    "parentAiActionSentEvent": MessageLookupByLibrary.simpleMessage(
      "Added to calendar",
    ),
    "parentAiActionSentNote": MessageLookupByLibrary.simpleMessage("Note sent"),
    "parentAiAskingAbout": m67,
    "parentAiChangeChild": MessageLookupByLibrary.simpleMessage("Change child"),
    "parentAiEmptyBody": MessageLookupByLibrary.simpleMessage(
      "The assistant only sees what your child allows you to view: schedule, scores, attendance, homework, tuition.",
    ),
    "parentAiEmptyTitle": m68,
    "parentAiEntrySubtitle": MessageLookupByLibrary.simpleMessage(
      "Weekly summary, missing homework, feedback, tuition",
    ),
    "parentAiEntryTitle": m69,
    "parentAiInputHint": MessageLookupByLibrary.simpleMessage(
      "Ask about your child\'s learning…",
    ),
    "parentAiOpen": MessageLookupByLibrary.simpleMessage("Ask the assistant"),
    "parentAiPickChildConfirm": MessageLookupByLibrary.simpleMessage("Select"),
    "parentAiPickChildSubtitle": MessageLookupByLibrary.simpleMessage(
      "Switching child starts a new conversation.",
    ),
    "parentAiPickChildTitle": MessageLookupByLibrary.simpleMessage(
      "Which child?",
    ),
    "parentAiSuggestFeedback": MessageLookupByLibrary.simpleMessage(
      "What did the teacher say about the latest session?",
    ),
    "parentAiSuggestHomework": MessageLookupByLibrary.simpleMessage(
      "Any homework not submitted yet?",
    ),
    "parentAiSuggestTuition": MessageLookupByLibrary.simpleMessage(
      "Any tuition due this month?",
    ),
    "parentAiSuggestWeek": MessageLookupByLibrary.simpleMessage(
      "How is my child doing this week?",
    ),
    "parentAiThinking": m70,
    "parentAiTitle": MessageLookupByLibrary.simpleMessage("Assistant"),
    "parentAlertHomework": MessageLookupByLibrary.simpleMessage("Homework"),
    "parentAlertPartialDetail": m71,
    "parentAlertPartialFirst": m72,
    "parentAlertPartialTag": MessageLookupByLibrary.simpleMessage(
      "Incomplete data",
    ),
    "parentAnalyticsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load learning analytics",
    ),
    "parentApiForbidden": MessageLookupByLibrary.simpleMessage(
      "You don\'t have permission to view this information for your child.",
    ),
    "parentApiLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load data. Please try again.",
    ),
    "parentApiNotLinked": MessageLookupByLibrary.simpleMessage(
      "Your account is not linked (or the link is not active yet) with this child.",
    ),
    "parentAttendanceCellLabel": m73,
    "parentAttendanceNotExcused": MessageLookupByLibrary.simpleMessage(
      "No request sent",
    ),
    "parentAttendanceRateUnit": MessageLookupByLibrary.simpleMessage(
      "attendance",
    ),
    "parentAttendanceRequestLate": MessageLookupByLibrary.simpleMessage(
      "Send a late request",
    ),
    "parentAttendanceSentRequests": m74,
    "parentAttendanceSentRequestsPlain": MessageLookupByLibrary.simpleMessage(
      "Sent requests",
    ),
    "parentAttendanceSessionsUnit": MessageLookupByLibrary.simpleMessage(
      "sessions",
    ),
    "parentAttendanceStatSessions": MessageLookupByLibrary.simpleMessage(
      "Sessions",
    ),
    "parentAttendanceSummarySub": m75,
    "parentBuyAddCourse": MessageLookupByLibrary.simpleMessage("Add course"),
    "parentBuyAlreadyAdded": MessageLookupByLibrary.simpleMessage(
      "Already added",
    ),
    "parentBuyCancelOrder": MessageLookupByLibrary.simpleMessage(
      "Cancel order",
    ),
    "parentBuyCancelOrderContent": m76,
    "parentBuyCancelOrderTitle": MessageLookupByLibrary.simpleMessage(
      "Cancel this order?",
    ),
    "parentBuyChange": MessageLookupByLibrary.simpleMessage("Change"),
    "parentBuyChangeClass": MessageLookupByLibrary.simpleMessage(
      "Change class",
    ),
    "parentBuyClassFrom": m77,
    "parentBuyClassFull": MessageLookupByLibrary.simpleMessage("Full"),
    "parentBuyClassMissing": MessageLookupByLibrary.simpleMessage(
      "Class not chosen",
    ),
    "parentBuyClassSeats": m78,
    "parentBuyClose": MessageLookupByLibrary.simpleMessage("Close"),
    "parentBuyCouponApplied": m79,
    "parentBuyCouponApply": MessageLookupByLibrary.simpleMessage("Apply"),
    "parentBuyCouponHint": MessageLookupByLibrary.simpleMessage(
      "Checked against your child\'s account when ordering",
    ),
    "parentBuyCouponLabel": MessageLookupByLibrary.simpleMessage(
      "Discount code",
    ),
    "parentBuyCouponPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Enter code",
    ),
    "parentBuyCouponRemove": MessageLookupByLibrary.simpleMessage("Remove"),
    "parentBuyCreateOrder": MessageLookupByLibrary.simpleMessage(
      "Create order",
    ),
    "parentBuyDiscountAtCheckout": MessageLookupByLibrary.simpleMessage(
      "Applied when ordering",
    ),
    "parentBuyEnrolledFree": MessageLookupByLibrary.simpleMessage(
      "Your child has been enrolled.",
    ),
    "parentBuyErrorClassFull": MessageLookupByLibrary.simpleMessage(
      "The chosen class just filled up. Choose another class.",
    ),
    "parentBuyErrorClassNotOpen": MessageLookupByLibrary.simpleMessage(
      "The chosen class is no longer open. Choose another class.",
    ),
    "parentBuyErrorClassRequired": MessageLookupByLibrary.simpleMessage(
      "This course is class-based. Choose a class for your child.",
    ),
    "parentBuyErrorCoupon": MessageLookupByLibrary.simpleMessage(
      "The code is invalid or your child cannot use it.",
    ),
    "parentBuyErrorCouponFirstOrder": MessageLookupByLibrary.simpleMessage(
      "This code is only for your child\'s first order.",
    ),
    "parentBuyErrorCouponUsed": MessageLookupByLibrary.simpleMessage(
      "Your child has used up this code.",
    ),
    "parentBuyErrorEnrolled": MessageLookupByLibrary.simpleMessage(
      "Your child already takes this course.",
    ),
    "parentBuyErrorGeneric": MessageLookupByLibrary.simpleMessage(
      "Could not complete the order. Please try again.",
    ),
    "parentBuyErrorIdempotencyMismatch": MessageLookupByLibrary.simpleMessage(
      "This request conflicts with an earlier one. Reload and place the order again.",
    ),
    "parentBuyErrorInProgress": MessageLookupByLibrary.simpleMessage(
      "The previous order is still being created. Please wait a moment.",
    ),
    "parentBuyErrorNoPermission": MessageLookupByLibrary.simpleMessage(
      "Your child has not allowed you to pay. Ask them to turn on \"Payment\" for parents.",
    ),
    "parentBuyErrorNotCancellable": MessageLookupByLibrary.simpleMessage(
      "This order can no longer be cancelled.",
    ),
    "parentBuyErrorNotForSale": MessageLookupByLibrary.simpleMessage(
      "A course in the order is no longer for sale.",
    ),
    "parentBuyErrorNotPurchaser": MessageLookupByLibrary.simpleMessage(
      "You can only cancel orders you bought for your child.",
    ),
    "parentBuyErrorOrderOpen": MessageLookupByLibrary.simpleMessage(
      "Your child already has an unpaid order for this course. Pay it in the Tuition tab.",
    ),
    "parentBuyErrorScheduleConflict": MessageLookupByLibrary.simpleMessage(
      "This class clashes with your child\'s schedule. Choose another class.",
    ),
    "parentBuyErrorValidation": MessageLookupByLibrary.simpleMessage(
      "Choose 1 to 10 valid courses.",
    ),
    "parentBuyErrorVerifying": MessageLookupByLibrary.simpleMessage(
      "A payment is being verified with the bank. Please check again in a few minutes.",
    ),
    "parentBuyFor": m80,
    "parentBuyForChildCta": MessageLookupByLibrary.simpleMessage(
      "Buy for child",
    ),
    "parentBuyMissingClass": m81,
    "parentBuyNoCourse": MessageLookupByLibrary.simpleMessage(
      "No course selected yet.",
    ),
    "parentBuyNoOpenClass": MessageLookupByLibrary.simpleMessage(
      "No open class",
    ),
    "parentBuyNoOpenClassHint": MessageLookupByLibrary.simpleMessage(
      "This course is not taking enrolments right now.",
    ),
    "parentBuyNoteHint": MessageLookupByLibrary.simpleMessage("Optional"),
    "parentBuyNoteLabel": MessageLookupByLibrary.simpleMessage("Note"),
    "parentBuyOrderCancelled": MessageLookupByLibrary.simpleMessage(
      "Order cancelled.",
    ),
    "parentBuyOrderedByParent": m82,
    "parentBuyPickChild": MessageLookupByLibrary.simpleMessage(
      "Choose a child",
    ),
    "parentBuyPickClass": MessageLookupByLibrary.simpleMessage("Choose class"),
    "parentBuyPickClassConfirm": MessageLookupByLibrary.simpleMessage("Choose"),
    "parentBuyPickClassTitle": MessageLookupByLibrary.simpleMessage(
      "Choose a class",
    ),
    "parentBuyRemoveCourse": MessageLookupByLibrary.simpleMessage(
      "Remove course",
    ),
    "parentBuySearchEmpty": MessageLookupByLibrary.simpleMessage(
      "No matching course",
    ),
    "parentBuySearchHint": MessageLookupByLibrary.simpleMessage(
      "Search course name",
    ),
    "parentBuySearchIdle": MessageLookupByLibrary.simpleMessage(
      "Type to search courses",
    ),
    "parentBuySelectedCourses": m83,
    "parentBuySelfPaced": MessageLookupByLibrary.simpleMessage("Self-paced"),
    "parentBuyTitle": MessageLookupByLibrary.simpleMessage(
      "Buy courses for child",
    ),
    "parentBuyTotalCourses": m84,
    "parentChildAll": m85,
    "parentChildAllHomeOnly": MessageLookupByLibrary.simpleMessage("Home only"),
    "parentChildBarHint": MessageLookupByLibrary.simpleMessage("Change child"),
    "parentChildDefaultName": MessageLookupByLibrary.simpleMessage("Child"),
    "parentChildLinkMore": MessageLookupByLibrary.simpleMessage(
      "Link another child profile",
    ),
    "parentChildNoName": MessageLookupByLibrary.simpleMessage("No name yet"),
    "parentChildPickerTitle": MessageLookupByLibrary.simpleMessage("Viewing"),
    "parentChildrenEmptyBody": MessageLookupByLibrary.simpleMessage(
      "Link a child profile to track learning progress",
    ),
    "parentChildrenEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No child profiles yet",
    ),
    "parentChildrenLinkedTitle": MessageLookupByLibrary.simpleMessage("Linked"),
    "parentChildrenPendingTitle": MessageLookupByLibrary.simpleMessage(
      "Pending",
    ),
    "parentChildrenRequestsTitle": MessageLookupByLibrary.simpleMessage(
      "Requests",
    ),
    "parentClassAttendanceAbsent": MessageLookupByLibrary.simpleMessage(
      "Absent",
    ),
    "parentClassAttendanceExcused": MessageLookupByLibrary.simpleMessage(
      "Excused",
    ),
    "parentClassAttendanceLate": MessageLookupByLibrary.simpleMessage("Late"),
    "parentClassAttendancePresent": MessageLookupByLibrary.simpleMessage(
      "Present",
    ),
    "parentClassDefaultName": MessageLookupByLibrary.simpleMessage("Class"),
    "parentClassHasRecording": MessageLookupByLibrary.simpleMessage(
      "Replay video available",
    ),
    "parentClassMetricAttendance": MessageLookupByLibrary.simpleMessage(
      "Attendance",
    ),
    "parentClassNoClassesMessage": m86,
    "parentClassNoSessions": MessageLookupByLibrary.simpleMessage(
      "This class has no sessions yet.",
    ),
    "parentClassNoTeacher": MessageLookupByLibrary.simpleMessage(
      "No teacher assigned yet",
    ),
    "parentClassNotFound": MessageLookupByLibrary.simpleMessage(
      "Class not found",
    ),
    "parentClassNotFoundMessage": MessageLookupByLibrary.simpleMessage(
      "This class doesn\'t belong to your child or is no longer available.",
    ),
    "parentClassQuizScore": m87,
    "parentClassSessionCancelled": MessageLookupByLibrary.simpleMessage(
      "Cancelled",
    ),
    "parentClassSessionCompleted": MessageLookupByLibrary.simpleMessage(
      "Completed",
    ),
    "parentClassSessionInProgress": MessageLookupByLibrary.simpleMessage(
      "In progress",
    ),
    "parentClassSessionToday": MessageLookupByLibrary.simpleMessage(
      "Just finished",
    ),
    "parentClassSessionUpcoming": MessageLookupByLibrary.simpleMessage(
      "Upcoming",
    ),
    "parentCopySummary": MessageLookupByLibrary.simpleMessage("Copy summary"),
    "parentCourseChildLearning": m88,
    "parentCourseDefaultName": MessageLookupByLibrary.simpleMessage("Course"),
    "parentCourseLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load course information. Please try again.",
    ),
    "parentCoursePendingOrder": m89,
    "parentCourseProgressLabel": MessageLookupByLibrary.simpleMessage(
      "Course progress",
    ),
    "parentCourseStudying": MessageLookupByLibrary.simpleMessage("In progress"),
    "parentCourseTrialLesson": MessageLookupByLibrary.simpleMessage("Trial"),
    "parentDemoDataBadge": MessageLookupByLibrary.simpleMessage("Demo data"),
    "parentDrawerAbsence": MessageLookupByLibrary.simpleMessage(
      "Request absence",
    ),
    "parentDrawerAttendance": MessageLookupByLibrary.simpleMessage(
      "Attendance",
    ),
    "parentDrawerGroupContact": MessageLookupByLibrary.simpleMessage("Contact"),
    "parentDrawerGroupTrack": MessageLookupByLibrary.simpleMessage(
      "Your child",
    ),
    "parentDrawerGroupTuition": MessageLookupByLibrary.simpleMessage("Tuition"),
    "parentDrawerInsights": MessageLookupByLibrary.simpleMessage(
      "Insights & feedback",
    ),
    "parentDrawerOrders": MessageLookupByLibrary.simpleMessage(
      "Orders & tuition",
    ),
    "parentDrawerPaymentHistory": MessageLookupByLibrary.simpleMessage(
      "Transaction history",
    ),
    "parentDrawerTeachers": MessageLookupByLibrary.simpleMessage(
      "Your child\'s teachers",
    ),
    "parentEvalAverage": MessageLookupByLibrary.simpleMessage("Avg score"),
    "parentEvalChatMessages": MessageLookupByLibrary.simpleMessage(
      "Chat messages",
    ),
    "parentEvalComment": MessageLookupByLibrary.simpleMessage("Comments"),
    "parentEvalComponents": MessageLookupByLibrary.simpleMessage("Breakdown"),
    "parentEvalComprehension": MessageLookupByLibrary.simpleMessage(
      "Understanding",
    ),
    "parentEvalDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Session review",
    ),
    "parentEvalDiscipline": MessageLookupByLibrary.simpleMessage("Discipline"),
    "parentEvalEmpty": MessageLookupByLibrary.simpleMessage(
      "No reviews yet. A review appears after your child finishes a video or live session.",
    ),
    "parentEvalEngagement": MessageLookupByLibrary.simpleMessage("Engagement"),
    "parentEvalFocus": MessageLookupByLibrary.simpleMessage("Focus"),
    "parentEvalHidden": MessageLookupByLibrary.simpleMessage("Hidden"),
    "parentEvalLateEarly": MessageLookupByLibrary.simpleMessage(
      "Late / left early",
    ),
    "parentEvalLateEarlyValue": m90,
    "parentEvalListTitle": MessageLookupByLibrary.simpleMessage(
      "Session reviews",
    ),
    "parentEvalLoadMore": MessageLookupByLibrary.simpleMessage("Load more"),
    "parentEvalMetrics": MessageLookupByLibrary.simpleMessage("Metrics"),
    "parentEvalMinutes": MessageLookupByLibrary.simpleMessage("Active min"),
    "parentEvalNeedsAttention": MessageLookupByLibrary.simpleMessage(
      "High risk",
    ),
    "parentEvalNotFound": MessageLookupByLibrary.simpleMessage(
      "This review was not found.",
    ),
    "parentEvalNoteHint": MessageLookupByLibrary.simpleMessage(
      "Your child is notified when you save",
    ),
    "parentEvalNoteLabel": MessageLookupByLibrary.simpleMessage(
      "Message to your child",
    ),
    "parentEvalNotePlaceholder": MessageLookupByLibrary.simpleMessage(
      "Encourage or remind your child",
    ),
    "parentEvalNoteSavedAt": m91,
    "parentEvalNoteSaving": MessageLookupByLibrary.simpleMessage("Saving…"),
    "parentEvalNoteTooLong": m92,
    "parentEvalOverall": MessageLookupByLibrary.simpleMessage("Overall"),
    "parentEvalParentActions": MessageLookupByLibrary.simpleMessage(
      "Suggestions for you",
    ),
    "parentEvalPauses": MessageLookupByLibrary.simpleMessage("Pauses"),
    "parentEvalRecent": MessageLookupByLibrary.simpleMessage("Recent"),
    "parentEvalRegenerate": MessageLookupByLibrary.simpleMessage(
      "Regenerate review",
    ),
    "parentEvalRegenerateLimited": MessageLookupByLibrary.simpleMessage(
      "This review was just regenerated. Please wait a few minutes.",
    ),
    "parentEvalRegenerateLimitedButton": MessageLookupByLibrary.simpleMessage(
      "Try again later",
    ),
    "parentEvalRegenerated": MessageLookupByLibrary.simpleMessage(
      "Review regenerated.",
    ),
    "parentEvalRewinds": MessageLookupByLibrary.simpleMessage("Rewinds"),
    "parentEvalRisk": MessageLookupByLibrary.simpleMessage("Risk"),
    "parentEvalRiskHigh": MessageLookupByLibrary.simpleMessage("High risk"),
    "parentEvalRiskLow": MessageLookupByLibrary.simpleMessage("Low"),
    "parentEvalRiskMedium": MessageLookupByLibrary.simpleMessage("Medium"),
    "parentEvalRiskShortHigh": MessageLookupByLibrary.simpleMessage("High"),
    "parentEvalRiskShortMedium": MessageLookupByLibrary.simpleMessage("Medium"),
    "parentEvalSourceLive": MessageLookupByLibrary.simpleMessage("Livestream"),
    "parentEvalSourceVideo": MessageLookupByLibrary.simpleMessage("Video"),
    "parentEvalTabSwitches": MessageLookupByLibrary.simpleMessage(
      "Tab switches",
    ),
    "parentEvalTotal": m93,
    "parentEvalUnread": MessageLookupByLibrary.simpleMessage("Not viewed"),
    "parentEvalUntitled": MessageLookupByLibrary.simpleMessage("Session"),
    "parentHome": MessageLookupByLibrary.simpleMessage("Home"),
    "parentHomeAbsentClass": m94,
    "parentHomeActionLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Unable to load action items",
    ),
    "parentHomeAllClear": MessageLookupByLibrary.simpleMessage(
      "All good, nothing to do",
    ),
    "parentHomeAnalyticsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Unable to load learning analytics",
    ),
    "parentHomeAvgScoreLabel": MessageLookupByLibrary.simpleMessage(
      "avg score",
    ),
    "parentHomeChildrenSyncFailed": MessageLookupByLibrary.simpleMessage(
      "The children list may not be up to date.",
    ),
    "parentHomeGradedClassesLabel": MessageLookupByLibrary.simpleMessage(
      "graded classes",
    ),
    "parentHomeGreetingFamily": m95,
    "parentHomeGreetingName": m96,
    "parentHomeLatestComment": MessageLookupByLibrary.simpleMessage(
      "New feedback",
    ),
    "parentHomeLoadFailedTitle": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load",
    ),
    "parentHomeNextSession": MessageLookupByLibrary.simpleMessage(
      "Next session",
    ),
    "parentHomeNoChildAction": MessageLookupByLibrary.simpleMessage(
      "Link child",
    ),
    "parentHomeNoChildBody": MessageLookupByLibrary.simpleMessage(
      "Link your child to follow their learning.",
    ),
    "parentHomeNoChildTitle": MessageLookupByLibrary.simpleMessage(
      "No child linked",
    ),
    "parentHomeShortcutAbsence": MessageLookupByLibrary.simpleMessage("Leave"),
    "parentHomeShortcutHomework": MessageLookupByLibrary.simpleMessage(
      "Homework",
    ),
    "parentHomeShortcutMessage": MessageLookupByLibrary.simpleMessage(
      "Message",
    ),
    "parentHomeThisWeek": MessageLookupByLibrary.simpleMessage("This week"),
    "parentHomeTodayEmpty": MessageLookupByLibrary.simpleMessage(
      "No classes today",
    ),
    "parentHomeTodayTitle": MessageLookupByLibrary.simpleMessage("Today"),
    "parentHomeTodoAllTitle": m97,
    "parentHomeTodoTitle": MessageLookupByLibrary.simpleMessage("To do"),
    "parentHomeTuitionAmount": m98,
    "parentHomeViewAllCount": m99,
    "parentHomeViewInsights": MessageLookupByLibrary.simpleMessage("Insights"),
    "parentHomeViewSchedule": MessageLookupByLibrary.simpleMessage(
      "View schedule",
    ),
    "parentHomeWeekNoSession": MessageLookupByLibrary.simpleMessage(
      "No session",
    ),
    "parentHomeWeekSessions": m100,
    "parentHomeWeekTitle": MessageLookupByLibrary.simpleMessage("This week"),
    "parentHomeWeekUpcoming": MessageLookupByLibrary.simpleMessage("Upcoming"),
    "parentHomeworkAllClearBody": m101,
    "parentHomeworkDaysLeft": m102,
    "parentHomeworkDetailLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load assignment information",
    ),
    "parentHomeworkDetailNotFound": MessageLookupByLibrary.simpleMessage(
      "Assignment information not found",
    ),
    "parentHomeworkDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Assignment details",
    ),
    "parentHomeworkDueAt": m103,
    "parentHomeworkEmptyAllMessage": m104,
    "parentHomeworkEmptyAllTitle": MessageLookupByLibrary.simpleMessage(
      "No assignments yet",
    ),
    "parentHomeworkEmptyFilterMessage": MessageLookupByLibrary.simpleMessage(
      "No assignments match the selected filter.",
    ),
    "parentHomeworkEmptyFilterTitle": MessageLookupByLibrary.simpleMessage(
      "No assignments in this section",
    ),
    "parentHomeworkEmptyOverdueMessage": MessageLookupByLibrary.simpleMessage(
      "The list isn\'t fully loaded, so some overdue assignments may not be shown yet.",
    ),
    "parentHomeworkEmptyOverdueTitle": MessageLookupByLibrary.simpleMessage(
      "No overdue assignments in the loaded list",
    ),
    "parentHomeworkExpiredAt": m105,
    "parentHomeworkFilterAll": MessageLookupByLibrary.simpleMessage("All"),
    "parentHomeworkFilterOverdue": MessageLookupByLibrary.simpleMessage(
      "Overdue",
    ),
    "parentHomeworkFilterSubmitted": MessageLookupByLibrary.simpleMessage(
      "Submitted",
    ),
    "parentHomeworkGradedResult": MessageLookupByLibrary.simpleMessage(
      "GRADED RESULT",
    ),
    "parentHomeworkHoursLeft": m106,
    "parentHomeworkLastSubmitted": m107,
    "parentHomeworkListLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load the assignment list",
    ),
    "parentHomeworkListLoadFailedMessage": MessageLookupByLibrary.simpleMessage(
      "Please check your connection or parent viewing permission and try again.",
    ),
    "parentHomeworkNoDueDate": MessageLookupByLibrary.simpleMessage(
      "No deadline yet",
    ),
    "parentHomeworkNoOverdue": MessageLookupByLibrary.simpleMessage(
      "No overdue homework",
    ),
    "parentHomeworkNoRequirements": MessageLookupByLibrary.simpleMessage(
      "No assignment description available for parents yet.",
    ),
    "parentHomeworkNoSubmission": MessageLookupByLibrary.simpleMessage(
      "Your child hasn\'t submitted yet",
    ),
    "parentHomeworkOverdueDays": m108,
    "parentHomeworkOverdueUnderOneDay": MessageLookupByLibrary.simpleMessage(
      "Overdue by less than 1 day",
    ),
    "parentHomeworkPartialNotice": m109,
    "parentHomeworkShowingFirst": m110,
    "parentHomeworkShowingOf": m111,
    "parentHomeworkStatusAwaitingGrade": MessageLookupByLibrary.simpleMessage(
      "Submitted, awaiting grading",
    ),
    "parentHomeworkStatusCompleted": MessageLookupByLibrary.simpleMessage(
      "Completed",
    ),
    "parentHomeworkStatusGradingError": MessageLookupByLibrary.simpleMessage(
      "Grading error, reprocessing",
    ),
    "parentHomeworkStatusNotPassed": MessageLookupByLibrary.simpleMessage(
      "Submitted, not passed",
    ),
    "parentHomeworkStatusNotSubmitted": MessageLookupByLibrary.simpleMessage(
      "Not submitted",
    ),
    "parentHomeworkStatusOverdueNotSubmitted":
        MessageLookupByLibrary.simpleMessage("Overdue, not submitted"),
    "parentHomeworkSubmissionCount": m112,
    "parentHomeworkTagCompleted": MessageLookupByLibrary.simpleMessage(
      "COMPLETED",
    ),
    "parentHomeworkTagDueOn": m113,
    "parentHomeworkTagExpired": MessageLookupByLibrary.simpleMessage("EXPIRED"),
    "parentHomeworkTagNoDue": MessageLookupByLibrary.simpleMessage(
      "NO DEADLINE",
    ),
    "parentHomeworkTagOverdue": MessageLookupByLibrary.simpleMessage("OVERDUE"),
    "parentHomeworkTagUrgent": MessageLookupByLibrary.simpleMessage("DUE SOON"),
    "parentHomeworkTestCasesPassed": m114,
    "parentHomeworkTitle": MessageLookupByLibrary.simpleMessage("Homework"),
    "parentHomeworkUnderOneHourLeft": MessageLookupByLibrary.simpleMessage(
      "Less than 1 hour left",
    ),
    "parentHomeworkUntitled": MessageLookupByLibrary.simpleMessage(
      "Untitled assignment",
    ),
    "parentInboxEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "The system doesn\'t provide per-child feedback and weekly reports yet.",
    ),
    "parentInboxEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No analytics for your child yet",
    ),
    "parentInboxRefreshFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t refresh the inbox. Please try again.",
    ),
    "parentInsightAttention": MessageLookupByLibrary.simpleMessage(
      "Needs attention",
    ),
    "parentInsightBreakthrough": MessageLookupByLibrary.simpleMessage(
      "Breakthrough progress",
    ),
    "parentInsightReward": MessageLookupByLibrary.simpleMessage("Reward"),
    "parentInsightsAttendanceRate": MessageLookupByLibrary.simpleMessage(
      "Attendance",
    ),
    "parentInsightsAverageScore": MessageLookupByLibrary.simpleMessage(
      "Average score",
    ),
    "parentInsightsByBucket": MessageLookupByLibrary.simpleMessage("Details"),
    "parentInsightsCriteria": MessageLookupByLibrary.simpleMessage("Criteria"),
    "parentInsightsNoDataMessage": MessageLookupByLibrary.simpleMessage(
      "The system doesn\'t provide weekly reports, trends and in-depth feedback to parents yet. See grades and course progress in the other sections.",
    ),
    "parentInsightsNoNotes": MessageLookupByLibrary.simpleMessage(
      "No warnings in this period.",
    ),
    "parentInsightsNotes": MessageLookupByLibrary.simpleMessage("Notes"),
    "parentInsightsOverdue": MessageLookupByLibrary.simpleMessage("Overdue"),
    "parentInsightsPeriodMonth": MessageLookupByLibrary.simpleMessage(
      "Last 4 weeks",
    ),
    "parentInsightsPeriodWeek": MessageLookupByLibrary.simpleMessage(
      "Last 7 days",
    ),
    "parentInsightsPrevious": m115,
    "parentInsightsRuleBased": MessageLookupByLibrary.simpleMessage(
      "Figures are computed by fixed rules from grades, submissions and attendance (no AI).",
    ),
    "parentInsightsSeries": MessageLookupByLibrary.simpleMessage(
      "During the period",
    ),
    "parentInsightsStreakDays": m116,
    "parentInsightsSubmitted": MessageLookupByLibrary.simpleMessage(
      "Submitted",
    ),
    "parentInsightsSubmittedCount": m117,
    "parentInsightsSummary": MessageLookupByLibrary.simpleMessage("Summary"),
    "parentInsightsTabReport": MessageLookupByLibrary.simpleMessage("Report"),
    "parentInsightsTabScores": MessageLookupByLibrary.simpleMessage("Scores"),
    "parentInsightsTabTime": MessageLookupByLibrary.simpleMessage("Time"),
    "parentInsightsTabWeekly": MessageLookupByLibrary.simpleMessage("Weekly"),
    "parentLabelUnavailable": m118,
    "parentLearnDueLabel": MessageLookupByLibrary.simpleMessage("Due"),
    "parentLearnFilterToSubmit": MessageLookupByLibrary.simpleMessage(
      "To submit",
    ),
    "parentLearnHeroNotSubmitted": MessageLookupByLibrary.simpleMessage(
      "Not submitted",
    ),
    "parentLearnHomeroomNote": MessageLookupByLibrary.simpleMessage(
      "Homeroom teacher note",
    ),
    "parentLearnHomeworkAwaitingReview": m119,
    "parentLearnHomeworkAwaitingReviewHint":
        MessageLookupByLibrary.simpleMessage(
          "Submitted, awaiting grade or not passed",
        ),
    "parentLearnHomeworkNotSubmitted": m120,
    "parentLearnHomeworkOverdue": m121,
    "parentLearnHomeworkToSubmit": m122,
    "parentLearnLiveHint": MessageLookupByLibrary.simpleMessage(
      "Live, upcoming and past",
    ),
    "parentLearnRecommendedTitle": MessageLookupByLibrary.simpleMessage(
      "Suggested courses",
    ),
    "parentLearnRemindChild": MessageLookupByLibrary.simpleMessage(
      "Remind child",
    ),
    "parentLearnSectionChildWork": MessageLookupByLibrary.simpleMessage(
      "Child\'s work",
    ),
    "parentLearnSectionClasses": MessageLookupByLibrary.simpleMessage(
      "Classes",
    ),
    "parentLearnSectionCourses": MessageLookupByLibrary.simpleMessage(
      "Online courses",
    ),
    "parentLearnSectionHomework": MessageLookupByLibrary.simpleMessage(
      "Homework",
    ),
    "parentLearnSectionInsights": MessageLookupByLibrary.simpleMessage(
      "Insights",
    ),
    "parentLearnSectionRequirements": MessageLookupByLibrary.simpleMessage(
      "Assignment",
    ),
    "parentLearnSectionSessions": MessageLookupByLibrary.simpleMessage(
      "Sessions",
    ),
    "parentLearnSectionSuggestions": MessageLookupByLibrary.simpleMessage(
      "Suggestions",
    ),
    "parentLearnSeeMore": MessageLookupByLibrary.simpleMessage("See more"),
    "parentLearnSessionEvalsHint": MessageLookupByLibrary.simpleMessage(
      "AI review after each lesson",
    ),
    "parentLearnStatAverage": MessageLookupByLibrary.simpleMessage(
      "avg. progress",
    ),
    "parentLearnStatEnrolled": MessageLookupByLibrary.simpleMessage(
      "enrolled courses",
    ),
    "parentLearnStatSessions": MessageLookupByLibrary.simpleMessage("sessions"),
    "parentLearnSubmissionLabel": MessageLookupByLibrary.simpleMessage(
      "Submission",
    ),
    "parentLearnTabReport": MessageLookupByLibrary.simpleMessage("Feedback"),
    "parentLearnTabScores": MessageLookupByLibrary.simpleMessage("Scores"),
    "parentLearnTabTime": MessageLookupByLibrary.simpleMessage("Time"),
    "parentLearnTabWeekly": MessageLookupByLibrary.simpleMessage("Weekly"),
    "parentLearnViewSuggested": MessageLookupByLibrary.simpleMessage(
      "View suggested courses",
    ),
    "parentLearning": MessageLookupByLibrary.simpleMessage("Learning"),
    "parentLearningClassCount": m123,
    "parentLearningLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load learning data. Please try again.",
    ),
    "parentLearningNewInsights": m124,
    "parentLearningNoClasses": MessageLookupByLibrary.simpleMessage(
      "No classes yet",
    ),
    "parentLearningNoCourseProgress": MessageLookupByLibrary.simpleMessage(
      "No course progress yet",
    ),
    "parentLearningNoPendingHomework": MessageLookupByLibrary.simpleMessage(
      "No homework to submit",
    ),
    "parentLearningNoSuggestedTopic": MessageLookupByLibrary.simpleMessage(
      "No new suggested topics",
    ),
    "parentLearningOverdueSoon": m125,
    "parentLearningTitle": MessageLookupByLibrary.simpleMessage(
      "Your child\'s learning",
    ),
    "parentLinkCancelFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t cancel the request, please try again.",
    ),
    "parentLinkCancelRequest": MessageLookupByLibrary.simpleMessage(
      "Cancel request",
    ),
    "parentLinkCancelRequestContent": m126,
    "parentLinkCancelRequestTitle": MessageLookupByLibrary.simpleMessage(
      "Cancel link request?",
    ),
    "parentLinkCancelledOn": m127,
    "parentLinkChild": MessageLookupByLibrary.simpleMessage(
      "Link child profile",
    ),
    "parentLinkChildUnlinked": MessageLookupByLibrary.simpleMessage(
      "Unlinked from your child.",
    ),
    "parentLinkCooldownUntil": m128,
    "parentLinkDobHelper": MessageLookupByLibrary.simpleMessage(
      "Replaces the date on your child\'s profile when they accept. Children under 18 can\'t turn off your access or unlink on their own.",
    ),
    "parentLinkDobHint": MessageLookupByLibrary.simpleMessage(
      "Tap to choose a date",
    ),
    "parentLinkDobLabel": MessageLookupByLibrary.simpleMessage(
      "Child\'s date of birth",
    ),
    "parentLinkDobRequired": MessageLookupByLibrary.simpleMessage(
      "Please choose your child\'s date of birth.",
    ),
    "parentLinkEmailHelper": MessageLookupByLibrary.simpleMessage(
      "Your child confirms in the app.",
    ),
    "parentLinkEmailHint": MessageLookupByLibrary.simpleMessage(
      "e.g. child@example.com",
    ),
    "parentLinkEmailInvalid": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid student account email.",
    ),
    "parentLinkEmailLabel": MessageLookupByLibrary.simpleMessage(
      "Child\'s email",
    ),
    "parentLinkEmailRequired": MessageLookupByLibrary.simpleMessage(
      "Please enter your child\'s student account email.",
    ),
    "parentLinkLoadSentFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load sent requests.",
    ),
    "parentLinkMessageLabel": MessageLookupByLibrary.simpleMessage(
      "Message to your child (optional)",
    ),
    "parentLinkMessageTooLong": m129,
    "parentLinkPendingSentOn": m130,
    "parentLinkRejectedOn": m131,
    "parentLinkRelationshipLabel": MessageLookupByLibrary.simpleMessage(
      "You are",
    ),
    "parentLinkRelationshipRequired": MessageLookupByLibrary.simpleMessage(
      "Please choose your relationship to your child.",
    ),
    "parentLinkRequestCancelled": MessageLookupByLibrary.simpleMessage(
      "Link request cancelled.",
    ),
    "parentLinkRequestSent": MessageLookupByLibrary.simpleMessage(
      "Link request sent. Your child needs to sign in and confirm.",
    ),
    "parentLinkResend": MessageLookupByLibrary.simpleMessage("Resend"),
    "parentLinkResendNeedsDob": MessageLookupByLibrary.simpleMessage(
      "This old request has no date of birth. Send a new request with your child\'s date of birth.",
    ),
    "parentLinkSendFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t send the request, please try again.",
    ),
    "parentLinkSendRateLimited": MessageLookupByLibrary.simpleMessage(
      "You\'ve sent too many link requests. Please try again later.",
    ),
    "parentLinkSendTitle": MessageLookupByLibrary.simpleMessage(
      "Send link request",
    ),
    "parentLinkStatusCancelled": MessageLookupByLibrary.simpleMessage(
      "Cancelled",
    ),
    "parentLinkStatusPending": MessageLookupByLibrary.simpleMessage(
      "Waiting for your child to confirm",
    ),
    "parentLinkStatusRejected": MessageLookupByLibrary.simpleMessage(
      "Declined",
    ),
    "parentLinkUnlinkFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t unlink, please try again.",
    ),
    "parentLiveEmpty": MessageLookupByLibrary.simpleMessage(
      "Your child has no live sessions yet.",
    ),
    "parentLiveHasEvaluation": MessageLookupByLibrary.simpleMessage("Reviewed"),
    "parentLiveHasRecording": MessageLookupByLibrary.simpleMessage("Recording"),
    "parentLiveSectionEnded": MessageLookupByLibrary.simpleMessage("Ended"),
    "parentLiveSectionNow": MessageLookupByLibrary.simpleMessage("Now"),
    "parentLiveSectionUpcoming": MessageLookupByLibrary.simpleMessage(
      "Upcoming",
    ),
    "parentLiveStatusCancelled": MessageLookupByLibrary.simpleMessage(
      "Cancelled",
    ),
    "parentLiveStatusDone": MessageLookupByLibrary.simpleMessage("Attended"),
    "parentLiveStatusEnded": MessageLookupByLibrary.simpleMessage("Ended"),
    "parentLiveStatusLive": MessageLookupByLibrary.simpleMessage("Live now"),
    "parentLiveStatusUpcoming": MessageLookupByLibrary.simpleMessage(
      "Upcoming",
    ),
    "parentLiveSummarySubtitle": m132,
    "parentLiveTitle": MessageLookupByLibrary.simpleMessage("Live sessions"),
    "parentLiveUntitled": MessageLookupByLibrary.simpleMessage("Live session"),
    "parentLiveViewEval": MessageLookupByLibrary.simpleMessage("View"),
    "parentLoadErrorGeneric": MessageLookupByLibrary.simpleMessage(
      "Something went wrong. Please try again.",
    ),
    "parentLoadErrorHomeUnknown": MessageLookupByLibrary.simpleMessage(
      "Unable to load data right now.",
    ),
    "parentLoadErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "Unable to connect to the server. Please check your network.",
    ),
    "parentLoadErrorScheduleUnknown": MessageLookupByLibrary.simpleMessage(
      "Unable to load the schedule. Please tap \"Try again\".",
    ),
    "parentLoadErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "Connection timed out. Please check your network and try again.",
    ),
    "parentLoadErrorUnauthorized": MessageLookupByLibrary.simpleMessage(
      "Your session has expired. Please sign in again.",
    ),
    "parentManageChildren": MessageLookupByLibrary.simpleMessage(
      "Manage children",
    ),
    "parentManageChildrenError": m133,
    "parentMaterialNoLink": m134,
    "parentMessageTeacher": MessageLookupByLibrary.simpleMessage("Message"),
    "parentNavAccount": MessageLookupByLibrary.simpleMessage("Account"),
    "parentNavSchedule": MessageLookupByLibrary.simpleMessage("Schedule"),
    "parentNetworkErrorRetry": MessageLookupByLibrary.simpleMessage(
      "Check your network connection and try again.",
    ),
    "parentNo": MessageLookupByLibrary.simpleMessage("No"),
    "parentOnline": MessageLookupByLibrary.simpleMessage("Online"),
    "parentP1InsightAttendanceDenied": MessageLookupByLibrary.simpleMessage(
      "You don\'t have permission to view attendance",
    ),
    "parentP1InsightGradesDenied": MessageLookupByLibrary.simpleMessage(
      "You don\'t have permission to view grades",
    ),
    "parentP1ScheduleAtCampus": MessageLookupByLibrary.simpleMessage(
      "On campus",
    ),
    "parentP1ScheduleOngoing": MessageLookupByLibrary.simpleMessage(
      "In progress",
    ),
    "parentP1ScheduleOnline": MessageLookupByLibrary.simpleMessage("Online"),
    "parentP1ScheduleRoom": m135,
    "parentP1TimetableDenied": MessageLookupByLibrary.simpleMessage(
      "You don\'t have permission to view this child\'s schedule",
    ),
    "parentP1TimetableEmpty": MessageLookupByLibrary.simpleMessage(
      "No timetable data yet",
    ),
    "parentP1TimetableFrom": m136,
    "parentP1TimetableLiveTitle": MessageLookupByLibrary.simpleMessage(
      "Upcoming online sessions",
    ),
    "parentP1TimetableLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load the timetable",
    ),
    "parentP1TimetableNotLinked": MessageLookupByLibrary.simpleMessage(
      "This child isn\'t linked or the link isn\'t active yet",
    ),
    "parentP1TimetableRetry": MessageLookupByLibrary.simpleMessage("Retry"),
    "parentP1TimetableRoom": m137,
    "parentP1TimetableTitle": MessageLookupByLibrary.simpleMessage(
      "Weekly timetable",
    ),
    "parentP1TimetableUntil": m138,
    "parentP1UpcomingLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load the schedule right now",
    ),
    "parentP2AbsenceApproved": MessageLookupByLibrary.simpleMessage("Approved"),
    "parentP2AbsenceCancelAction": MessageLookupByLibrary.simpleMessage(
      "Cancel request",
    ),
    "parentP2AbsenceCancelConfirmBody": MessageLookupByLibrary.simpleMessage(
      "The teacher won\'t review this request anymore. You can send a new one later.",
    ),
    "parentP2AbsenceCancelConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Cancel this request?",
    ),
    "parentP2AbsenceCancelledNotice": MessageLookupByLibrary.simpleMessage(
      "Absence request cancelled.",
    ),
    "parentP2AbsenceCancelledStatus": MessageLookupByLibrary.simpleMessage(
      "Cancelled",
    ),
    "parentP2AbsenceCreatedNotice": MessageLookupByLibrary.simpleMessage(
      "Absence request sent.",
    ),
    "parentP2AbsenceEmpty": MessageLookupByLibrary.simpleMessage(
      "No absence requests yet.",
    ),
    "parentP2AbsenceEmptyFiltered": MessageLookupByLibrary.simpleMessage(
      "No requests with this status.",
    ),
    "parentP2AbsenceFilterAll": MessageLookupByLibrary.simpleMessage("All"),
    "parentP2AbsenceKeep": MessageLookupByLibrary.simpleMessage("Keep"),
    "parentP2AbsencePending": MessageLookupByLibrary.simpleMessage("Pending"),
    "parentP2AbsenceReason": m139,
    "parentP2AbsenceRejected": MessageLookupByLibrary.simpleMessage("Rejected"),
    "parentP2AbsenceReviewNote": m140,
    "parentP2AbsenceSentAt": m141,
    "parentP2AbsenceUnknownStatus": MessageLookupByLibrary.simpleMessage(
      "Unknown",
    ),
    "parentP2AttendanceAbsent": MessageLookupByLibrary.simpleMessage("Absent"),
    "parentP2AttendanceCheckIn": m142,
    "parentP2AttendanceEmpty": MessageLookupByLibrary.simpleMessage(
      "No attendance data yet.",
    ),
    "parentP2AttendanceExcused": MessageLookupByLibrary.simpleMessage(
      "Excused",
    ),
    "parentP2AttendanceLate": MessageLookupByLibrary.simpleMessage("Late"),
    "parentP2AttendanceLateMinutes": m143,
    "parentP2AttendancePresent": MessageLookupByLibrary.simpleMessage(
      "Present",
    ),
    "parentP2AttendanceUnknown": MessageLookupByLibrary.simpleMessage(
      "Unknown",
    ),
    "parentP2ErrorAlreadyApproved": MessageLookupByLibrary.simpleMessage(
      "The teacher already approved an absence for this session.",
    ),
    "parentP2ErrorCancel": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t cancel the request, please try again.",
    ),
    "parentP2ErrorClassArchived": MessageLookupByLibrary.simpleMessage(
      "This class is archived, absence requests are closed.",
    ),
    "parentP2ErrorConfirmRequired": MessageLookupByLibrary.simpleMessage(
      "Your child has missed several sessions. Please confirm before sending, then try again.",
    ),
    "parentP2ErrorDuplicate": MessageLookupByLibrary.simpleMessage(
      "A pending request already exists for this session.",
    ),
    "parentP2ErrorLoad": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load data. Please try again.",
    ),
    "parentP2ErrorNoPermission": MessageLookupByLibrary.simpleMessage(
      "You don\'t have permission to view this for your child.",
    ),
    "parentP2ErrorNotLinked": MessageLookupByLibrary.simpleMessage(
      "The link with this child is inactive or was removed.",
    ),
    "parentP2ErrorNotPending": MessageLookupByLibrary.simpleMessage(
      "This request was already processed and can\'t be cancelled.",
    ),
    "parentP2ErrorNotRequester": MessageLookupByLibrary.simpleMessage(
      "Your child sent this request, so only they can cancel it. The class teacher will review it.",
    ),
    "parentP2ErrorRequestNotFound": MessageLookupByLibrary.simpleMessage(
      "Absence request not found.",
    ),
    "parentP2ErrorSessionCancelled": MessageLookupByLibrary.simpleMessage(
      "This session was cancelled, no request needed.",
    ),
    "parentP2ErrorSessionNotFound": MessageLookupByLibrary.simpleMessage(
      "This session wasn\'t found for your child.",
    ),
    "parentP2ErrorSessionStarted": MessageLookupByLibrary.simpleMessage(
      "This session has already started. Requests must be sent before it begins.",
    ),
    "parentP2ErrorSubmit": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t send the request, please try again.",
    ),
    "parentP2ErrorValidation": MessageLookupByLibrary.simpleMessage(
      "Some information is invalid, please check again.",
    ),
    "parentP2FormHelper": MessageLookupByLibrary.simpleMessage(
      "Cancelled sessions and sessions with a request can\'t be chosen. The class teacher will review it.",
    ),
    "parentP2FormNoSessions": MessageLookupByLibrary.simpleMessage(
      "Your child has no upcoming sessions to request absence for.",
    ),
    "parentP2FormReasonHint": MessageLookupByLibrary.simpleMessage(
      "E.g. My child has a fever and will miss this session.",
    ),
    "parentP2FormReasonLabel": MessageLookupByLibrary.simpleMessage("Reason"),
    "parentP2FormReasonRequired": MessageLookupByLibrary.simpleMessage(
      "Please enter a reason.",
    ),
    "parentP2FormReasonTooLong": m144,
    "parentP2FormSessionLabel": MessageLookupByLibrary.simpleMessage(
      "Choose a session",
    ),
    "parentP2FormSessionRequested": MessageLookupByLibrary.simpleMessage(
      "Already requested",
    ),
    "parentP2FormSessionRequired": MessageLookupByLibrary.simpleMessage(
      "Please choose a session.",
    ),
    "parentP2FormSubmit": MessageLookupByLibrary.simpleMessage("Send request"),
    "parentP2LoadMore": MessageLookupByLibrary.simpleMessage("Load more"),
    "parentP2NoData": MessageLookupByLibrary.simpleMessage("No data yet"),
    "parentP2SessionNumber": m145,
    "parentP2SessionPast": MessageLookupByLibrary.simpleMessage("Already held"),
    "parentP2StaleData": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t refresh, data may be out of date.",
    ),
    "parentP2UnknownClass": MessageLookupByLibrary.simpleMessage("Class"),
    "parentP3AiReportGenerating": MessageLookupByLibrary.simpleMessage(
      "Preparing the report…",
    ),
    "parentP3AiReportRefresh": MessageLookupByLibrary.simpleMessage("Refresh"),
    "parentP3AiReportSourceOther": m146,
    "parentP3AiReportSourceRule": MessageLookupByLibrary.simpleMessage(
      "Generated automatically by fixed rules from your child\'s scores, attendance and study time. Not written by a teacher.",
    ),
    "parentP3AiReportUnavailable": MessageLookupByLibrary.simpleMessage(
      "No report for this period yet. It is created once your child has enough learning data.",
    ),
    "parentP3AiReportUpdatedAt": m147,
    "parentP3AverageFocus": MessageLookupByLibrary.simpleMessage(
      "Avg. focus score",
    ),
    "parentP3FocusNote": MessageLookupByLibrary.simpleMessage(
      "The 0–100 score is computed automatically by fixed rules from video-watching behaviour (watch time, tab switches, inactivity).",
    ),
    "parentP3FocusOutOf100": m148,
    "parentP3FocusScoreTitle": MessageLookupByLibrary.simpleMessage(
      "Focus score (0–100)",
    ),
    "parentP3HoursMinutesValue": m149,
    "parentP3MetricAttendance": MessageLookupByLibrary.simpleMessage(
      "Attendance",
    ),
    "parentP3MetricAttitude": MessageLookupByLibrary.simpleMessage(
      "Learning attitude",
    ),
    "parentP3MetricFocus": MessageLookupByLibrary.simpleMessage("Focus"),
    "parentP3MetricProgress": MessageLookupByLibrary.simpleMessage(
      "Progress vs. goal",
    ),
    "parentP3MinutesValue": m150,
    "parentP3NoData": MessageLookupByLibrary.simpleMessage("No data yet"),
    "parentP3NoFocusDataHint": MessageLookupByLibrary.simpleMessage(
      "Data appears once your child studies video lessons on the platform.",
    ),
    "parentP3NoFocusScore": MessageLookupByLibrary.simpleMessage(
      "No study session in this period was long enough to compute focus.",
    ),
    "parentP3NoScore": MessageLookupByLibrary.simpleMessage("No score"),
    "parentP3PeriodLabel": MessageLookupByLibrary.simpleMessage("Period"),
    "parentP3RateLimited": MessageLookupByLibrary.simpleMessage(
      "Too many requests. Please try again in a few seconds.",
    ),
    "parentP3RiskHigh": MessageLookupByLibrary.simpleMessage(
      "Drop-off risk: high",
    ),
    "parentP3RiskLow": MessageLookupByLibrary.simpleMessage(
      "Drop-off risk: low",
    ),
    "parentP3RiskMedium": MessageLookupByLibrary.simpleMessage(
      "Drop-off risk: medium",
    ),
    "parentP3StaleData": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t refresh. Showing previous data.",
    ),
    "parentP3StudyMinutesTitle": MessageLookupByLibrary.simpleMessage(
      "Study time (minutes)",
    ),
    "parentP3TotalMinutes": MessageLookupByLibrary.simpleMessage(
      "Total study time",
    ),
    "parentP3Unavailable": MessageLookupByLibrary.simpleMessage(
      "This feature is temporarily unavailable. Please try again later.",
    ),
    "parentP4BankUnavailable": MessageLookupByLibrary.simpleMessage(
      "Could not reach the bank. Please check again later.",
    ),
    "parentP4Class": MessageLookupByLibrary.simpleMessage("Class"),
    "parentP4Discount": MessageLookupByLibrary.simpleMessage("Discount"),
    "parentP4EmptyFiltered": MessageLookupByLibrary.simpleMessage(
      "No orders with this status.",
    ),
    "parentP4FilterAll": MessageLookupByLibrary.simpleMessage("All"),
    "parentP4HeaderTitle": MessageLookupByLibrary.simpleMessage("Tuition"),
    "parentP4LoadMore": MessageLookupByLibrary.simpleMessage("Load more"),
    "parentP4NoData": MessageLookupByLibrary.simpleMessage("No data yet"),
    "parentP4OrderDetail": MessageLookupByLibrary.simpleMessage(
      "Order details",
    ),
    "parentP4OrderNotFound": MessageLookupByLibrary.simpleMessage(
      "This order was not found.",
    ),
    "parentP4OrderNumber": m151,
    "parentP4PaidAt": MessageLookupByLibrary.simpleMessage("Paid at"),
    "parentP4StaleDetail": MessageLookupByLibrary.simpleMessage(
      "Could not refresh the order; showing loaded data.",
    ),
    "parentP4StateFailed": MessageLookupByLibrary.simpleMessage("Unsuccessful"),
    "parentP4StatePending": MessageLookupByLibrary.simpleMessage("Unpaid"),
    "parentP4StateSuccess": MessageLookupByLibrary.simpleMessage("Paid"),
    "parentP4StateUnknown": MessageLookupByLibrary.simpleMessage("Reconciling"),
    "parentP4StatusCancelled": MessageLookupByLibrary.simpleMessage(
      "Cancelled",
    ),
    "parentP4StatusCompleted": MessageLookupByLibrary.simpleMessage(
      "Completed",
    ),
    "parentP4StatusExpired": MessageLookupByLibrary.simpleMessage("Expired"),
    "parentP4StatusPending": MessageLookupByLibrary.simpleMessage("Pending"),
    "parentP4StatusProcessing": MessageLookupByLibrary.simpleMessage(
      "Awaiting transfer",
    ),
    "parentP4StatusRefunded": MessageLookupByLibrary.simpleMessage("Refunded"),
    "parentP4StatusUnknown": MessageLookupByLibrary.simpleMessage("Unknown"),
    "parentP4Subtotal": MessageLookupByLibrary.simpleMessage("Subtotal"),
    "parentP4Tax": MessageLookupByLibrary.simpleMessage("Tax"),
    "parentP4Total": MessageLookupByLibrary.simpleMessage("Total"),
    "parentP5InvitationAccept": MessageLookupByLibrary.simpleMessage("Accept"),
    "parentP5InvitationAccepted": MessageLookupByLibrary.simpleMessage(
      "Invitation accepted. Your child is now linked.",
    ),
    "parentP5InvitationExpired": MessageLookupByLibrary.simpleMessage(
      "Expired",
    ),
    "parentP5InvitationExpiresInDays": m152,
    "parentP5InvitationExpiresInHours": m153,
    "parentP5InvitationInvitesYou": m154,
    "parentP5InvitationReject": MessageLookupByLibrary.simpleMessage("Decline"),
    "parentP5InvitationRejectContent": m155,
    "parentP5InvitationRejectTitle": MessageLookupByLibrary.simpleMessage(
      "Decline invitation?",
    ),
    "parentP5InvitationRejected": MessageLookupByLibrary.simpleMessage(
      "Invitation declined.",
    ),
    "parentP5InvitationRespondFailed": MessageLookupByLibrary.simpleMessage(
      "Could not respond to the invitation. Please try again.",
    ),
    "parentP5InvitationUnknownChild": MessageLookupByLibrary.simpleMessage(
      "Student",
    ),
    "parentP5InvitationsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load invitations from your children.",
    ),
    "parentP5InvitationsTitle": MessageLookupByLibrary.simpleMessage(
      "Invitations from your children",
    ),
    "parentP5MessageTeacher": MessageLookupByLibrary.simpleMessage(
      "Message a teacher",
    ),
    "parentP5MsgNotAllowed": MessageLookupByLibrary.simpleMessage(
      "You can\'t message this teacher. Check that your child is still linked and that teacher contact is allowed for the link.",
    ),
    "parentP5Retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "parentP5TeacherContactsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load the teacher list.",
    ),
    "parentP5TeacherContactsMissingInstructor":
        MessageLookupByLibrary.simpleMessage(
          "Your children\'s courses have no teacher information yet.",
        ),
    "parentP5TeacherContactsNoCourses": MessageLookupByLibrary.simpleMessage(
      "Your children have no courses yet, so there is no teacher to message.",
    ),
    "parentP5TeacherContactsTitle": MessageLookupByLibrary.simpleMessage(
      "Your children\'s teachers",
    ),
    "parentP5TeacherContext": m156,
    "parentP5TeacherFallbackName": MessageLookupByLibrary.simpleMessage(
      "Teacher",
    ),
    "parentPayAmountBillions": m157,
    "parentPayAmountButton": m158,
    "parentPayAmountMillions": m159,
    "parentPayAmountThousands": m160,
    "parentPayBackToTuition": MessageLookupByLibrary.simpleMessage(
      "Back to Tuition",
    ),
    "parentPayCourses": MessageLookupByLibrary.simpleMessage("Courses"),
    "parentPayCreatedBy": m161,
    "parentPayDemoLabel": MessageLookupByLibrary.simpleMessage("Sample data"),
    "parentPayDeniedChild": m162,
    "parentPayDeniedText": MessageLookupByLibrary.simpleMessage(
      "Ask your child to turn on Tuition access.",
    ),
    "parentPayDeniedTitle": MessageLookupByLibrary.simpleMessage(
      "No permission yet",
    ),
    "parentPayDownloadReceipt": MessageLookupByLibrary.simpleMessage(
      "Download receipt",
    ),
    "parentPayEmptyText": MessageLookupByLibrary.simpleMessage(
      "Orders your child creates will appear here.",
    ),
    "parentPayEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No orders yet",
    ),
    "parentPayFilterPending": MessageLookupByLibrary.simpleMessage("Pending"),
    "parentPayHeroPaidYear": MessageLookupByLibrary.simpleMessage(
      "Paid this year",
    ),
    "parentPayHeroPendingCount": MessageLookupByLibrary.simpleMessage(
      "Pending orders",
    ),
    "parentPayHistory": MessageLookupByLibrary.simpleMessage("History"),
    "parentPayHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "No transactions",
    ),
    "parentPayHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "Transaction history",
    ),
    "parentPayHoldToday": MessageLookupByLibrary.simpleMessage(
      "Held until today",
    ),
    "parentPayHoldUntil": m163,
    "parentPayLateNote": MessageLookupByLibrary.simpleMessage(
      "Payment received after the deadline, it will be refunded.",
    ),
    "parentPayMonth": m164,
    "parentPayMonthShort": m165,
    "parentPayOnBehalf": MessageLookupByLibrary.simpleMessage("Pay for child"),
    "parentPayOrderedByChild": m166,
    "parentPayQrAccount": MessageLookupByLibrary.simpleMessage("Account no."),
    "parentPayQrAmount": MessageLookupByLibrary.simpleMessage("Amount"),
    "parentPayQrChecking": MessageLookupByLibrary.simpleMessage("Checking…"),
    "parentPayQrConfirm": MessageLookupByLibrary.simpleMessage(
      "I\'ve transferred",
    ),
    "parentPayQrContent": MessageLookupByLibrary.simpleMessage("Description"),
    "parentPayQrCopied": m167,
    "parentPayQrCopy": m168,
    "parentPayQrCreateFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t create the payment code",
    ),
    "parentPayQrExhausted": MessageLookupByLibrary.simpleMessage(
      "No transfer yet. We keep reconciling in the background.",
    ),
    "parentPayQrExpiresIn": m169,
    "parentPayQrNoQr": MessageLookupByLibrary.simpleMessage(
      "Transfer using the details below.",
    ),
    "parentPayQrNotFound": m170,
    "parentPayQrNotPayable": MessageLookupByLibrary.simpleMessage(
      "This order can no longer be paid.",
    ),
    "parentPayQrRecheck": MessageLookupByLibrary.simpleMessage("Check again"),
    "parentPayQrScanHint": MessageLookupByLibrary.simpleMessage(
      "Scan with your banking app",
    ),
    "parentPayQrSemantics": MessageLookupByLibrary.simpleMessage("VietQR code"),
    "parentPayQrTitle": MessageLookupByLibrary.simpleMessage("Payment"),
    "parentPayQrWaiting": MessageLookupByLibrary.simpleMessage(
      "When done, tap the button below.",
    ),
    "parentPayReceiptFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t download the receipt.",
    ),
    "parentPayReceiptNotAvailable": MessageLookupByLibrary.simpleMessage(
      "The receipt is available once the order is fully paid.",
    ),
    "parentPayReconciling": MessageLookupByLibrary.simpleMessage("Reconciling"),
    "parentPayRefundedSuffix": MessageLookupByLibrary.simpleMessage("refunded"),
    "parentPayReopenQr": MessageLookupByLibrary.simpleMessage("Reopen QR code"),
    "parentPayResultErrorText": MessageLookupByLibrary.simpleMessage(
      "Money you sent is safe. Try again in a few minutes.",
    ),
    "parentPayResultErrorTitle": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t check yet",
    ),
    "parentPayResultExpiredTitle": MessageLookupByLibrary.simpleMessage(
      "QR code expired",
    ),
    "parentPayResultOrderCode": MessageLookupByLibrary.simpleMessage("Order"),
    "parentPayResultSuccessText": MessageLookupByLibrary.simpleMessage(
      "The course is now in your child\'s account.",
    ),
    "parentPaySectionPending": MessageLookupByLibrary.simpleMessage(
      "Awaiting payment",
    ),
    "parentPaySectionRecent": MessageLookupByLibrary.simpleMessage(
      "Recent orders",
    ),
    "parentPaySegmentDone": MessageLookupByLibrary.simpleMessage("Done"),
    "parentPaySegmentPending": MessageLookupByLibrary.simpleMessage("To pay"),
    "parentPayTransferNote": MessageLookupByLibrary.simpleMessage(
      "Already transferred? Don\'t transfer again.",
    ),
    "parentPayViewOrder": MessageLookupByLibrary.simpleMessage("View order"),
    "parentPaymentLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load tuition data.",
    ),
    "parentPermAttendanceSub": MessageLookupByLibrary.simpleMessage(
      "Present, absent or late in each class",
    ),
    "parentPermAttendanceTitle": MessageLookupByLibrary.simpleMessage(
      "See attendance",
    ),
    "parentPermGradesSub": MessageLookupByLibrary.simpleMessage(
      "Assignment, quiz and final grades",
    ),
    "parentPermGradesTitle": MessageLookupByLibrary.simpleMessage("See grades"),
    "parentPermItemAttendance": MessageLookupByLibrary.simpleMessage(
      "attendance",
    ),
    "parentPermItemGrades": MessageLookupByLibrary.simpleMessage("grades"),
    "parentPermItemProgress": MessageLookupByLibrary.simpleMessage("progress"),
    "parentPermLinkedSince": m171,
    "parentPermMinorText": MessageLookupByLibrary.simpleMessage(
      "You\'re under 18, so you can only turn permissions on, not off.",
    ),
    "parentPermMinorTitle": MessageLookupByLibrary.simpleMessage(
      "Your parent manages this account",
    ),
    "parentPermProgressSub": MessageLookupByLibrary.simpleMessage(
      "Lessons completed, streak, study time",
    ),
    "parentPermProgressTitle": MessageLookupByLibrary.simpleMessage(
      "See learning progress",
    ),
    "parentPermSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t save the permissions. Try again later.",
    ),
    "parentPermSaved": MessageLookupByLibrary.simpleMessage(
      "Parent\'s access saved.",
    ),
    "parentPermSummary": m172,
    "parentPermSummaryNone": MessageLookupByLibrary.simpleMessage(
      "can\'t see your data",
    ),
    "parentPleaseTryAgain": MessageLookupByLibrary.simpleMessage(
      "Please try again.",
    ),
    "parentPreviewDataDefault": MessageLookupByLibrary.simpleMessage(
      "DEMO DATA — figures are for preview only, not real learning results.",
    ),
    "parentProgressChildNotFound": MessageLookupByLibrary.simpleMessage(
      "Your child\'s information was not found.",
    ),
    "parentProgressForbidden": MessageLookupByLibrary.simpleMessage(
      "You don\'t have permission to view your child\'s learning progress.",
    ),
    "parentProgressLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load learning progress. Please try again.",
    ),
    "parentProgressLoadFailedTitle": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load progress",
    ),
    "parentProgressLoadedScope": m173,
    "parentProgressNoChildMessage": MessageLookupByLibrary.simpleMessage(
      "Link your child\'s account to follow their learning progress.",
    ),
    "parentProgressNoChildTitle": MessageLookupByLibrary.simpleMessage(
      "No linked child yet",
    ),
    "parentProgressNoCourses": MessageLookupByLibrary.simpleMessage(
      "No courses yet",
    ),
    "parentProgressNoCoursesBody": m174,
    "parentProgressNoData": MessageLookupByLibrary.simpleMessage(
      "No progress data yet",
    ),
    "parentProgressNoDataMessage": MessageLookupByLibrary.simpleMessage(
      "The system has no progress data for your child yet.",
    ),
    "parentProgressShowingCourses": m175,
    "parentProgressStudyingCompleted": m176,
    "parentProgressTimeout": MessageLookupByLibrary.simpleMessage(
      "Connection timed out. Please try again.",
    ),
    "parentProgressTitle": MessageLookupByLibrary.simpleMessage(
      "Learning progress",
    ),
    "parentRecommendedEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "The system has no per-child course recommendations yet.",
    ),
    "parentRecommendedEmptyTitle": m177,
    "parentRecommendedFree": MessageLookupByLibrary.simpleMessage("Free"),
    "parentRecommendedLessons": m178,
    "parentRecommendedRuleSubtitle": MessageLookupByLibrary.simpleMessage(
      "Based on the courses your child is taking",
    ),
    "parentRecommendedSkillSubtitle": MessageLookupByLibrary.simpleMessage(
      "Based on learning skill analysis",
    ),
    "parentRecordingChip": MessageLookupByLibrary.simpleMessage("Recording"),
    "parentRecordingDurationHm": m179,
    "parentRecordingDurationM": m180,
    "parentRecordingEmpty": MessageLookupByLibrary.simpleMessage(
      "This session has no recording.",
    ),
    "parentRecordingEvalRow": MessageLookupByLibrary.simpleMessage(
      "Session evaluation",
    ),
    "parentRecordingEvalSection": MessageLookupByLibrary.simpleMessage(
      "Evaluation",
    ),
    "parentRecordingEvalSub": MessageLookupByLibrary.simpleMessage(
      "Teacher feedback and focus score",
    ),
    "parentRecordingFailed": MessageLookupByLibrary.simpleMessage(
      "This recording failed and can\'t be played",
    ),
    "parentRecordingForbiddenText": MessageLookupByLibrary.simpleMessage(
      "Your child is no longer in this session, so its recording can\'t be opened.",
    ),
    "parentRecordingForbiddenTextNamed": m181,
    "parentRecordingForbiddenTitle": MessageLookupByLibrary.simpleMessage(
      "Can\'t view this recording",
    ),
    "parentRecordingInfoClass": MessageLookupByLibrary.simpleMessage("Class"),
    "parentRecordingInfoTime": MessageLookupByLibrary.simpleMessage("Time"),
    "parentRecordingItem": MessageLookupByLibrary.simpleMessage(
      "Session recording",
    ),
    "parentRecordingLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load the recordings.",
    ),
    "parentRecordingPart": m182,
    "parentRecordingProcessing": MessageLookupByLibrary.simpleMessage(
      "Processing, check back in a few minutes",
    ),
    "parentRecordingSection": MessageLookupByLibrary.simpleMessage(
      "Session recording",
    ),
    "parentRecordingUnavailable": MessageLookupByLibrary.simpleMessage(
      "This recording can\'t be played yet",
    ),
    "parentReminderCopied": MessageLookupByLibrary.simpleMessage(
      "Message copied! You can paste it into Zalo/SMS to send to your child.",
    ),
    "parentReminderCopyFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t copy the message, please try again.",
    ),
    "parentReminderMessage": m183,
    "parentScheduleDayHeader": m184,
    "parentScheduleDayToday": MessageLookupByLibrary.simpleMessage("Today"),
    "parentScheduleEmptyWeekBody": MessageLookupByLibrary.simpleMessage(
      "No more classes this week.",
    ),
    "parentScheduleEmptyWeekTitle": MessageLookupByLibrary.simpleMessage(
      "No classes",
    ),
    "parentScheduleNextWeek": MessageLookupByLibrary.simpleMessage("Next week"),
    "parentSchedulePrevWeek": MessageLookupByLibrary.simpleMessage(
      "Previous week",
    ),
    "parentScheduleQuickAttendance": m185,
    "parentScheduleStatUnexcused": MessageLookupByLibrary.simpleMessage(
      "Unexcused absences",
    ),
    "parentScheduleStatWeekSessions": MessageLookupByLibrary.simpleMessage(
      "Sessions left this week",
    ),
    "parentScheduleTitle": MessageLookupByLibrary.simpleMessage(
      "Your child\'s schedule",
    ),
    "parentScheduleTopicFallback": m186,
    "parentSearchClearQuery": MessageLookupByLibrary.simpleMessage(
      "Clear search",
    ),
    "parentSearchClearRecent": MessageLookupByLibrary.simpleMessage("Clear"),
    "parentSearchFilterAll": MessageLookupByLibrary.simpleMessage("All"),
    "parentSearchFilterClasses": MessageLookupByLibrary.simpleMessage(
      "Classes",
    ),
    "parentSearchFilterCourses": MessageLookupByLibrary.simpleMessage(
      "Courses",
    ),
    "parentSearchFilterHomework": MessageLookupByLibrary.simpleMessage(
      "Homework",
    ),
    "parentSearchFilterOrders": MessageLookupByLibrary.simpleMessage("Orders"),
    "parentSearchHint": MessageLookupByLibrary.simpleMessage(
      "Search classes, homework, courses, orders",
    ),
    "parentSearchLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load your children\'s data",
    ),
    "parentSearchNoResults": MessageLookupByLibrary.simpleMessage("No results"),
    "parentSearchPartialFailed": MessageLookupByLibrary.simpleMessage(
      "Some data couldn\'t be loaded",
    ),
    "parentSearchRecent": MessageLookupByLibrary.simpleMessage("Recent"),
    "parentSearchRetry": MessageLookupByLibrary.simpleMessage("Try again"),
    "parentSessionCommentTitle": MessageLookupByLibrary.simpleMessage(
      "Teacher\'s comment",
    ),
    "parentSessionContentTitle": MessageLookupByLibrary.simpleMessage(
      "Content",
    ),
    "parentSessionDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Class session",
    ),
    "parentSessionExpired": MessageLookupByLibrary.simpleMessage(
      "Your session has expired.",
    ),
    "parentSessionKvChild": MessageLookupByLibrary.simpleMessage("Child"),
    "parentSessionKvClass": MessageLookupByLibrary.simpleMessage("Class"),
    "parentSessionKvNote": MessageLookupByLibrary.simpleMessage("Note"),
    "parentSessionKvQuiz": MessageLookupByLibrary.simpleMessage("Quick quiz"),
    "parentSessionKvRoom": MessageLookupByLibrary.simpleMessage("Room"),
    "parentSessionKvTeacher": MessageLookupByLibrary.simpleMessage("Teacher"),
    "parentSessionKvTime": MessageLookupByLibrary.simpleMessage("Time"),
    "parentSessionLeaveApproved": MessageLookupByLibrary.simpleMessage(
      "Leave approved",
    ),
    "parentSessionLeavePending": MessageLookupByLibrary.simpleMessage(
      "Leave pending",
    ),
    "parentSessionMessageNamed": m187,
    "parentSessionMessageTeacher": MessageLookupByLibrary.simpleMessage(
      "Message teacher",
    ),
    "parentSessionRequestLeave": MessageLookupByLibrary.simpleMessage(
      "Request leave for this class",
    ),
    "parentSessionShareMenu": MessageLookupByLibrary.simpleMessage(
      "Share session",
    ),
    "parentSessionShareSummary": m188,
    "parentSessionStatusCancelled": MessageLookupByLibrary.simpleMessage(
      "Cancelled",
    ),
    "parentSessionStatusEnded": MessageLookupByLibrary.simpleMessage("Ended"),
    "parentSessionStatusLive": MessageLookupByLibrary.simpleMessage(
      "In progress",
    ),
    "parentSessionStatusRescheduled": MessageLookupByLibrary.simpleMessage(
      "Rescheduled",
    ),
    "parentSessionStatusUpcoming": MessageLookupByLibrary.simpleMessage(
      "Upcoming",
    ),
    "parentSessionViewRequest": MessageLookupByLibrary.simpleMessage(
      "View request",
    ),
    "parentShareSessionTitle": MessageLookupByLibrary.simpleMessage(
      "SHARE SESSION INFO",
    ),
    "parentSummaryCopied": MessageLookupByLibrary.simpleMessage(
      "Summary copied to clipboard.",
    ),
    "parentSummaryCopyFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t copy the summary, please try again.",
    ),
    "parentTeacherMessageShort": MessageLookupByLibrary.simpleMessage(
      "Message",
    ),
    "parentUnlinkChild": MessageLookupByLibrary.simpleMessage("Unlink"),
    "parentUnlinkChildContent": m189,
    "parentUnlinkChildTitle": MessageLookupByLibrary.simpleMessage(
      "Unlink from your child?",
    ),
    "passwordAndSecurity": MessageLookupByLibrary.simpleMessage(
      "Password & Security",
    ),
    "passwordChangedSuccess": MessageLookupByLibrary.simpleMessage(
      "Password changed successfully",
    ),
    "passwordHint": MessageLookupByLibrary.simpleMessage("Enter password"),
    "passwordLabel": MessageLookupByLibrary.simpleMessage("Password"),
    "passwordSecurityHint": MessageLookupByLibrary.simpleMessage(
      "Password, 2FA, login devices",
    ),
    "payload": MessageLookupByLibrary.simpleMessage("Payload"),
    "payloadCapacity": MessageLookupByLibrary.simpleMessage("Payload Capacity"),
    "payloadTitle": MessageLookupByLibrary.simpleMessage("Payload"),
    "periapsis": MessageLookupByLibrary.simpleMessage("Periapsis"),
    "personalEventAddTitle": MessageLookupByLibrary.simpleMessage(
      "Add personal event",
    ),
    "personalEventAllDay": MessageLookupByLibrary.simpleMessage("All day"),
    "personalEventCancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "personalEventDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "personalEventDeleteError": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t delete the personal event. Please try again.",
    ),
    "personalEventDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "This personal event will be removed from your calendar.",
    ),
    "personalEventDeleteTitle": m190,
    "personalEventDeletedMessage": MessageLookupByLibrary.simpleMessage(
      "Personal event deleted",
    ),
    "personalEventEditAction": MessageLookupByLibrary.simpleMessage("Edit"),
    "personalEventEditTitle": MessageLookupByLibrary.simpleMessage(
      "Edit personal event",
    ),
    "personalEventEndBeforeStart": MessageLookupByLibrary.simpleMessage(
      "Must be after the start time",
    ),
    "personalEventFieldDate": MessageLookupByLibrary.simpleMessage("Date"),
    "personalEventFieldEnd": MessageLookupByLibrary.simpleMessage("Ends"),
    "personalEventFieldLocation": MessageLookupByLibrary.simpleMessage(
      "Location",
    ),
    "personalEventFieldNote": MessageLookupByLibrary.simpleMessage("Note"),
    "personalEventFieldReminder": MessageLookupByLibrary.simpleMessage(
      "Remind before",
    ),
    "personalEventFieldStart": MessageLookupByLibrary.simpleMessage("Starts"),
    "personalEventFieldTime": MessageLookupByLibrary.simpleMessage("Time"),
    "personalEventFieldTitle": MessageLookupByLibrary.simpleMessage("Title"),
    "personalEventGone": MessageLookupByLibrary.simpleMessage(
      "This personal event no longer exists.",
    ),
    "personalEventLabel": MessageLookupByLibrary.simpleMessage("Personal"),
    "personalEventOnlyYou": MessageLookupByLibrary.simpleMessage(
      "Personal · only you can see it",
    ),
    "personalEventRemindBefore": m191,
    "personalEventReminderDays": m192,
    "personalEventReminderHours": m193,
    "personalEventReminderMinutes": m194,
    "personalEventReminderNone": MessageLookupByLibrary.simpleMessage(
      "No reminder",
    ),
    "personalEventSave": MessageLookupByLibrary.simpleMessage("Save"),
    "personalEventSaveError": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t save the personal event. Please try again.",
    ),
    "personalEventSavedMessage": MessageLookupByLibrary.simpleMessage(
      "Personal event saved",
    ),
    "personalEventTitleRequired": MessageLookupByLibrary.simpleMessage(
      "Enter a title",
    ),
    "phoneLabel": MessageLookupByLibrary.simpleMessage("Phone Number"),
    "pleaseSelectRole": MessageLookupByLibrary.simpleMessage(
      "Please go back to select a role",
    ),
    "portfolio": MessageLookupByLibrary.simpleMessage("Portfolio"),
    "position": MessageLookupByLibrary.simpleMessage("Position"),
    "positionHint": MessageLookupByLibrary.simpleMessage("E.g: UI/UX Designer"),
    "premium": MessageLookupByLibrary.simpleMessage("Premium"),
    "present": MessageLookupByLibrary.simpleMessage("Present"),
    "pressKit": MessageLookupByLibrary.simpleMessage("Press Kit"),
    "previewPortfolio": MessageLookupByLibrary.simpleMessage("Preview"),
    "printCertificate": MessageLookupByLibrary.simpleMessage("Print"),
    "privacy": MessageLookupByLibrary.simpleMessage("Privacy"),
    "privacyActivityEveryone": MessageLookupByLibrary.simpleMessage("Everyone"),
    "privacyActivityFriends": MessageLookupByLibrary.simpleMessage(
      "Friends only",
    ),
    "privacyActivityNone": MessageLookupByLibrary.simpleMessage("No one"),
    "privacyActivitySection": MessageLookupByLibrary.simpleMessage(
      "Activity status",
    ),
    "privacyLeaderboardAnonymous": MessageLookupByLibrary.simpleMessage(
      "Anonymous",
    ),
    "privacyLeaderboardAnonymousHint": MessageLookupByLibrary.simpleMessage(
      "Shown as “Anonymous learner”",
    ),
    "privacyLeaderboardName": MessageLookupByLibrary.simpleMessage("Full name"),
    "privacyLeaderboardSection": MessageLookupByLibrary.simpleMessage(
      "Name on leaderboards",
    ),
    "privacyLeaderboardUsername": MessageLookupByLibrary.simpleMessage(
      "Username",
    ),
    "privacyLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load privacy settings",
    ),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage("Privacy Policy"),
    "privacyProfileFriends": MessageLookupByLibrary.simpleMessage("Friends"),
    "privacyProfileFriendsHint": MessageLookupByLibrary.simpleMessage(
      "Only friends see everything; others see name and photo",
    ),
    "privacyProfileHidden": MessageLookupByLibrary.simpleMessage("Hidden"),
    "privacyProfileHiddenHint": MessageLookupByLibrary.simpleMessage(
      "Others cannot open your profile",
    ),
    "privacyProfilePrivate": MessageLookupByLibrary.simpleMessage("Private"),
    "privacyProfilePrivateHint": MessageLookupByLibrary.simpleMessage(
      "Others only see your name and photo",
    ),
    "privacyProfilePublic": MessageLookupByLibrary.simpleMessage("Public"),
    "privacyProfilePublicHint": MessageLookupByLibrary.simpleMessage(
      "Everyone sees your full profile",
    ),
    "privacyProfileSection": MessageLookupByLibrary.simpleMessage(
      "Who can see your profile",
    ),
    "privacyRowSubtitle": MessageLookupByLibrary.simpleMessage(
      "Who sees your profile and leaderboard name",
    ),
    "privacySaveFailed": MessageLookupByLibrary.simpleMessage(
      "Could not save, your previous choice was restored",
    ),
    "privacySaved": MessageLookupByLibrary.simpleMessage("Saved"),
    "privacySettings": MessageLookupByLibrary.simpleMessage("Privacy"),
    "privatePortfolio": MessageLookupByLibrary.simpleMessage("Only me"),
    "proficiencyLevel": MessageLookupByLibrary.simpleMessage(
      "Proficiency level",
    ),
    "profileDobLockedHelper": MessageLookupByLibrary.simpleMessage(
      "You\'re linked with a parent, so you can\'t change your date of birth. If it\'s wrong, ask your parent or an admin.",
    ),
    "profileTitle": MessageLookupByLibrary.simpleMessage("Profile"),
    "programming": MessageLookupByLibrary.simpleMessage("Programming"),
    "progress": MessageLookupByLibrary.simpleMessage("Progress"),
    "projectName": MessageLookupByLibrary.simpleMessage("Project name"),
    "projectNameHint": MessageLookupByLibrary.simpleMessage("E.g: EduFlow"),
    "projectsCompleted": MessageLookupByLibrary.simpleMessage(
      "Projects completed",
    ),
    "propellant1Label": MessageLookupByLibrary.simpleMessage("Propellant 1"),
    "propellant2Label": MessageLookupByLibrary.simpleMessage("Propellant 2"),
    "publicPortfolio": MessageLookupByLibrary.simpleMessage("Public"),
    "quizAnswersHiddenBody": MessageLookupByLibrary.simpleMessage(
      "You can only see the score of this attempt.",
    ),
    "quizAnswersHiddenTitle": MessageLookupByLibrary.simpleMessage(
      "Your teacher hid the answers",
    ),
    "quizBackToLesson": MessageLookupByLibrary.simpleMessage("Back to lesson"),
    "quizContinue": MessageLookupByLibrary.simpleMessage("Continue"),
    "quizExit": MessageLookupByLibrary.simpleMessage("Exit"),
    "quizExitContent": MessageLookupByLibrary.simpleMessage(
      "Your progress will not be saved.",
    ),
    "quizExitTitle": MessageLookupByLibrary.simpleMessage("Exit quiz?"),
    "quizNext": MessageLookupByLibrary.simpleMessage("Next"),
    "quizNoTimeLimit": MessageLookupByLibrary.simpleMessage("No time limit"),
    "quizPrevious": MessageLookupByLibrary.simpleMessage("Previous"),
    "quizRetry": MessageLookupByLibrary.simpleMessage("Retry"),
    "quizReviewAnswered": MessageLookupByLibrary.simpleMessage("Answered"),
    "quizReviewSkipped": MessageLookupByLibrary.simpleMessage("Skipped"),
    "quizSubmit": MessageLookupByLibrary.simpleMessage("Submit"),
    "rating": MessageLookupByLibrary.simpleMessage("Rating"),
    "recentBadges": MessageLookupByLibrary.simpleMessage("Recent Badges"),
    "recoveryShips": MessageLookupByLibrary.simpleMessage("Recovery Ships"),
    "reddit": MessageLookupByLibrary.simpleMessage("Reddit"),
    "register": MessageLookupByLibrary.simpleMessage("Register"),
    "registerButton": MessageLookupByLibrary.simpleMessage("Register"),
    "registerSubtitle": MessageLookupByLibrary.simpleMessage(
      "Start your learning journey",
    ),
    "registerTitle": MessageLookupByLibrary.simpleMessage("Create Account"),
    "reload": MessageLookupByLibrary.simpleMessage("Reload"),
    "removeFromSaved": MessageLookupByLibrary.simpleMessage(
      "Removed from saved list",
    ),
    "reportIssue": MessageLookupByLibrary.simpleMessage("Report Issue"),
    "resendOtp": MessageLookupByLibrary.simpleMessage("Resend code"),
    "resendOtpIn": m195,
    "resetPasswordButton": MessageLookupByLibrary.simpleMessage(
      "Reset Password",
    ),
    "resetPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Reset Password",
    ),
    "retiredStatus": MessageLookupByLibrary.simpleMessage("Retired"),
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "reused": MessageLookupByLibrary.simpleMessage("Reused"),
    "reuses": m196,
    "roadsterDescription": MessageLookupByLibrary.simpleMessage(
      "Elon Musk\'s Tesla Roadster",
    ),
    "roadsterTitle": MessageLookupByLibrary.simpleMessage("Roadster"),
    "rocket": m7,
    "rocketBlock": MessageLookupByLibrary.simpleMessage("Block"),
    "rocketDetails": MessageLookupByLibrary.simpleMessage("Rocket Details"),
    "rocketName": MessageLookupByLibrary.simpleMessage("Rocket Name"),
    "rocketTitle": MessageLookupByLibrary.simpleMessage("Rocket"),
    "rocketType": MessageLookupByLibrary.simpleMessage("Type"),
    "rocketsTab": MessageLookupByLibrary.simpleMessage("Rockets"),
    "rocketsTitle": MessageLookupByLibrary.simpleMessage("Rockets"),
    "roleOrganization": MessageLookupByLibrary.simpleMessage("Organization"),
    "roleParent": MessageLookupByLibrary.simpleMessage("Parent"),
    "roleStudent": MessageLookupByLibrary.simpleMessage("Student"),
    "roleTeacher": MessageLookupByLibrary.simpleMessage("Teacher"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("Save Changes"),
    "saved": MessageLookupByLibrary.simpleMessage("Saved"),
    "saving": MessageLookupByLibrary.simpleMessage("Saving..."),
    "scheduleCourseNotFound": MessageLookupByLibrary.simpleMessage(
      "Course not found",
    ),
    "scheduleErrorLoadData": MessageLookupByLibrary.simpleMessage(
      "Cannot load data",
    ),
    "scheduleNotEnrolled": MessageLookupByLibrary.simpleMessage(
      "You are not enrolled in this course",
    ),
    "scheduleOpenItem": m197,
    "scheduleSessionCancelled": MessageLookupByLibrary.simpleMessage(
      "Cancelled",
    ),
    "scheduleSessionExtra": MessageLookupByLibrary.simpleMessage("Extra"),
    "securityEmails": MessageLookupByLibrary.simpleMessage(
      "Security notification emails",
    ),
    "securityEmailsHint": MessageLookupByLibrary.simpleMessage(
      "View official emails from us",
    ),
    "securityTitle": MessageLookupByLibrary.simpleMessage("Security"),
    "selectRoleSubtitle": MessageLookupByLibrary.simpleMessage(
      "Swipe to explore",
    ),
    "selectRoleTitle": MessageLookupByLibrary.simpleMessage("Select Role"),
    "semiMajorAxis": MessageLookupByLibrary.simpleMessage("Semi-major axis"),
    "sendResetCode": MessageLookupByLibrary.simpleMessage("Send Recovery Code"),
    "serverNotConfigured": MessageLookupByLibrary.simpleMessage(
      "Server not configured",
    ),
    "sessionDetailAttendance": MessageLookupByLibrary.simpleMessage(
      "Attendance",
    ),
    "sessionDetailAttendedRange": m198,
    "sessionDetailCheckClosed": MessageLookupByLibrary.simpleMessage(
      "Attendance for this session is closed",
    ),
    "sessionDetailCheckFailed": MessageLookupByLibrary.simpleMessage(
      "Could not record attendance. Please try again.",
    ),
    "sessionDetailCheckIn": MessageLookupByLibrary.simpleMessage("Check in"),
    "sessionDetailCheckOtherDay": MessageLookupByLibrary.simpleMessage(
      "You can only check in on the session day",
    ),
    "sessionDetailCheckOut": MessageLookupByLibrary.simpleMessage("Check out"),
    "sessionDetailCheckedInAt": m199,
    "sessionDetailClass": MessageLookupByLibrary.simpleMessage("Class"),
    "sessionDetailNotCheckedIn": MessageLookupByLibrary.simpleMessage(
      "Not checked in",
    ),
    "sessionDetailNotes": MessageLookupByLibrary.simpleMessage("Notes"),
    "sessionDetailOpenCourse": MessageLookupByLibrary.simpleMessage(
      "Open course",
    ),
    "sessionDetailRoom": MessageLookupByLibrary.simpleMessage("Room"),
    "sessionDetailTeacher": MessageLookupByLibrary.simpleMessage("Teacher"),
    "sessionDetailTitle": MessageLookupByLibrary.simpleMessage("Class session"),
    "sessionDetailTopic": MessageLookupByLibrary.simpleMessage("Topic"),
    "settingsAppearance": MessageLookupByLibrary.simpleMessage("Appearance"),
    "settingsAutoplayVideo": MessageLookupByLibrary.simpleMessage(
      "Autoplay video",
    ),
    "settingsCacheCleared": MessageLookupByLibrary.simpleMessage(
      "Cache cleared",
    ),
    "settingsClearCache": MessageLookupByLibrary.simpleMessage("Clear cache"),
    "settingsDarkTheme": MessageLookupByLibrary.simpleMessage("Dark theme"),
    "settingsEmailNotifications": MessageLookupByLibrary.simpleMessage(
      "Email notifications",
    ),
    "settingsFamily": MessageLookupByLibrary.simpleMessage("Family"),
    "settingsFamilyLink": MessageLookupByLibrary.simpleMessage("Parent link"),
    "settingsLanguage": MessageLookupByLibrary.simpleMessage("Language"),
    "settingsLanguageEnglish": MessageLookupByLibrary.simpleMessage("English"),
    "settingsLanguageSystem": MessageLookupByLibrary.simpleMessage(
      "Device language",
    ),
    "settingsLanguageVietnamese": MessageLookupByLibrary.simpleMessage(
      "Vietnamese",
    ),
    "settingsLearning": MessageLookupByLibrary.simpleMessage("Learning"),
    "settingsLinkChildren": MessageLookupByLibrary.simpleMessage(
      "Link children",
    ),
    "settingsNotifAchievements": MessageLookupByLibrary.simpleMessage(
      "Achievements, certificates and points",
    ),
    "settingsNotifCourseUpdates": MessageLookupByLibrary.simpleMessage(
      "Course updates and new lessons",
    ),
    "settingsNotifLoadFailed": m200,
    "settingsNotifNote": MessageLookupByLibrary.simpleMessage(
      "Turning an item off stops instant alerts for it, but those notifications still appear in your notification list. Account, payment, security and schedule reminder notifications are always sent.",
    ),
    "settingsNotifPromotions": MessageLookupByLibrary.simpleMessage(
      "Promotions",
    ),
    "settingsNotifQuizReminders": MessageLookupByLibrary.simpleMessage(
      "Quiz reminders",
    ),
    "settingsNotifSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t save notification settings. The previous value was restored.",
    ),
    "settingsNotifStreakReminders": MessageLookupByLibrary.simpleMessage(
      "Streak reminders",
    ),
    "settingsNotifications": MessageLookupByLibrary.simpleMessage(
      "Notifications",
    ),
    "settingsOther": MessageLookupByLibrary.simpleMessage("Other"),
    "settingsPlaybackSpeed": MessageLookupByLibrary.simpleMessage(
      "Default playback speed",
    ),
    "settingsPushNotifications": MessageLookupByLibrary.simpleMessage(
      "Push notifications",
    ),
    "settingsScheduleReminders": MessageLookupByLibrary.simpleMessage(
      "Schedule reminders",
    ),
    "settingsTitle": MessageLookupByLibrary.simpleMessage("Settings"),
    "settingsVersion": MessageLookupByLibrary.simpleMessage("Version"),
    "settingsWifiDownload": MessageLookupByLibrary.simpleMessage(
      "Download over Wi-Fi only",
    ),
    "share": MessageLookupByLibrary.simpleMessage("Share"),
    "shareOnSocial": MessageLookupByLibrary.simpleMessage(
      "Share portfolio on social media",
    ),
    "shortDescription": MessageLookupByLibrary.simpleMessage(
      "Short description",
    ),
    "shortDescriptionHint": MessageLookupByLibrary.simpleMessage(
      "E.g: Learning management system",
    ),
    "showQrCode": MessageLookupByLibrary.simpleMessage("Show QR Code"),
    "signOutHint": MessageLookupByLibrary.simpleMessage(
      "Sign out from your current account",
    ),
    "siteIdLabel": MessageLookupByLibrary.simpleMessage("Site ID:"),
    "skillName": MessageLookupByLibrary.simpleMessage("Skill name"),
    "skillNameHint": MessageLookupByLibrary.simpleMessage(
      "E.g: UI Design, Figma, React...",
    ),
    "skills": MessageLookupByLibrary.simpleMessage("Skills"),
    "skillsEarned": MessageLookupByLibrary.simpleMessage("Skills Earned"),
    "spaceXCoresTitle": MessageLookupByLibrary.simpleMessage(
      "SpaceX Falcon Cores",
    ),
    "specifications": MessageLookupByLibrary.simpleMessage("Specifications"),
    "splashTagline": MessageLookupByLibrary.simpleMessage(
      "Elevating education",
    ),
    "stagesLabel": MessageLookupByLibrary.simpleMessage("Stages"),
    "staticFireTest": MessageLookupByLibrary.simpleMessage("Static Fire Test"),
    "status": MessageLookupByLibrary.simpleMessage("Status"),
    "streak": MessageLookupByLibrary.simpleMessage("Streak"),
    "student": MessageLookupByLibrary.simpleMessage("Student"),
    "studentAbsenceAccountHint": MessageLookupByLibrary.simpleMessage(
      "Requests sent by you or your parents",
    ),
    "studentAbsenceCancelConfirmBody": m201,
    "studentAbsenceCreatedNotice": MessageLookupByLibrary.simpleMessage(
      "Request sent, waiting for the teacher to review",
    ),
    "studentAbsenceDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Request details",
    ),
    "studentAbsenceEmptyBody": MessageLookupByLibrary.simpleMessage(
      "To skip a session, open it in your schedule and tap \"Request absence\".",
    ),
    "studentAbsenceEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No requests yet",
    ),
    "studentAbsenceErrorConfirmRequired": MessageLookupByLibrary.simpleMessage(
      "Your absence numbers just changed. Review the warning, then tap \"Send anyway\".",
    ),
    "studentAbsenceErrorDuplicate": MessageLookupByLibrary.simpleMessage(
      "You already have a pending request for this session.",
    ),
    "studentAbsenceErrorNotRequester": MessageLookupByLibrary.simpleMessage(
      "This request was sent by your parent, only they can cancel it.",
    ),
    "studentAbsenceErrorNotStudent": MessageLookupByLibrary.simpleMessage(
      "This feature is only for students.",
    ),
    "studentAbsenceErrorSessionNotFound": MessageLookupByLibrary.simpleMessage(
      "This session isn\'t in any of your classes.",
    ),
    "studentAbsenceFiledByParent": MessageLookupByLibrary.simpleMessage(
      "Sent by parent",
    ),
    "studentAbsenceParentNotified": MessageLookupByLibrary.simpleMessage(
      "Linked parents will be notified about this request.",
    ),
    "studentAbsenceParentOnlyCancel": MessageLookupByLibrary.simpleMessage(
      "This request was sent by your parent. Only they can cancel it.",
    ),
    "studentAbsenceReasonHint": MessageLookupByLibrary.simpleMessage(
      "E.g. I have a fever and can\'t attend this session",
    ),
    "studentAbsenceReasonLabel": MessageLookupByLibrary.simpleMessage("Reason"),
    "studentAbsenceReasonRequired": MessageLookupByLibrary.simpleMessage(
      "Enter a reason",
    ),
    "studentAbsenceReasonTooLong": m202,
    "studentAbsenceRequestAction": MessageLookupByLibrary.simpleMessage(
      "Request absence",
    ),
    "studentAbsenceRequesterLabel": MessageLookupByLibrary.simpleMessage(
      "Sent by",
    ),
    "studentAbsenceRequesterParent": m203,
    "studentAbsenceRequesterSelf": MessageLookupByLibrary.simpleMessage("You"),
    "studentAbsenceReviewNoteLabel": MessageLookupByLibrary.simpleMessage(
      "Teacher\'s note",
    ),
    "studentAbsenceRowTitle": MessageLookupByLibrary.simpleMessage(
      "Absence request",
    ),
    "studentAbsenceSection": MessageLookupByLibrary.simpleMessage(
      "Absence request",
    ),
    "studentAbsenceSessionLabel": MessageLookupByLibrary.simpleMessage(
      "Session",
    ),
    "studentAbsenceStatusLabel": MessageLookupByLibrary.simpleMessage("Status"),
    "studentAbsenceSubmit": MessageLookupByLibrary.simpleMessage(
      "Send request",
    ),
    "studentAbsenceSubmitAnyway": MessageLookupByLibrary.simpleMessage(
      "Send anyway",
    ),
    "studentAbsenceTimeLabel": MessageLookupByLibrary.simpleMessage("Time"),
    "studentAbsenceTitle": MessageLookupByLibrary.simpleMessage(
      "Absence requests",
    ),
    "studentAchievementBadgeCount": m204,
    "studentAchievementBadgesLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load badges. Please try again.",
    ),
    "studentAchievementBadgesUnlocked": m205,
    "studentAchievementCompeteWalletTitle":
        MessageLookupByLibrary.simpleMessage("Compete & Wallet"),
    "studentAchievementContinueCourseFallback":
        MessageLookupByLibrary.simpleMessage("Your course"),
    "studentAchievementContinueLesson": m206,
    "studentAchievementContinueTag": MessageLookupByLibrary.simpleMessage(
      "CONTINUE LEARNING",
    ),
    "studentAchievementFilterLabel": MessageLookupByLibrary.simpleMessage(
      "Filter",
    ),
    "studentAchievementHeroCoursesLabel": MessageLookupByLibrary.simpleMessage(
      "courses completed",
    ),
    "studentAchievementHeroStreakLabel": MessageLookupByLibrary.simpleMessage(
      "day streak",
    ),
    "studentAchievementHeroStudiedLabel": MessageLookupByLibrary.simpleMessage(
      "studied",
    ),
    "studentAchievementLevelBadge": m207,
    "studentAchievementLevelLabel": m208,
    "studentAchievementLevelProgress": MessageLookupByLibrary.simpleMessage(
      "Level progress",
    ),
    "studentAchievementLevelProgressComplete":
        MessageLookupByLibrary.simpleMessage("Current level goal completed!"),
    "studentAchievementLevelProgressHint": m209,
    "studentAchievementLevelProgressTo": m210,
    "studentAchievementPodHoursLabel": MessageLookupByLibrary.simpleMessage(
      "Study time",
    ),
    "studentAchievementPodHoursValue": m211,
    "studentAchievementPodLessonsLabel": MessageLookupByLibrary.simpleMessage(
      "Completed",
    ),
    "studentAchievementPodLessonsValue": m212,
    "studentAchievementPodStreakLabel": MessageLookupByLibrary.simpleMessage(
      "Streak",
    ),
    "studentAchievementPodStreakValue": m213,
    "studentAchievementShortcutCoins": MessageLookupByLibrary.simpleMessage(
      "Coins",
    ),
    "studentAchievementShortcutVouchers": MessageLookupByLibrary.simpleMessage(
      "Vouchers",
    ),
    "studentAchievementStreakTitle": m214,
    "studentAchievementTotalStudyMinutes": m215,
    "studentAchievementTrendNoData": MessageLookupByLibrary.simpleMessage(
      "No weekly study data yet",
    ),
    "studentAchievementWeekdayFri": MessageLookupByLibrary.simpleMessage("Fri"),
    "studentAchievementWeekdayMon": MessageLookupByLibrary.simpleMessage("Mon"),
    "studentAchievementWeekdaySat": MessageLookupByLibrary.simpleMessage("Sat"),
    "studentAchievementWeekdaySun": MessageLookupByLibrary.simpleMessage("Sun"),
    "studentAchievementWeekdayThu": MessageLookupByLibrary.simpleMessage("Thu"),
    "studentAchievementWeekdayTue": MessageLookupByLibrary.simpleMessage("Tue"),
    "studentAchievementWeekdayWed": MessageLookupByLibrary.simpleMessage("Wed"),
    "studentAchievementXpEarned": m216,
    "studentAchievementXpValue": m217,
    "studentAiActionDraftHint": MessageLookupByLibrary.simpleMessage(
      "Drafted by the assistant. You can edit it before sending.",
    ),
    "studentAiActionMessageLabel": MessageLookupByLibrary.simpleMessage(
      "Message",
    ),
    "studentAiActionOpenDenied": MessageLookupByLibrary.simpleMessage(
      "You don\'t have access to this yet",
    ),
    "studentAiActionOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t open it. Try again.",
    ),
    "studentAiActionOpenNotFound": MessageLookupByLibrary.simpleMessage(
      "This content is no longer available",
    ),
    "studentAiActionSend": MessageLookupByLibrary.simpleMessage("Send"),
    "studentAiActionSendFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t send. Try again.",
    ),
    "studentAiActionSendVia": MessageLookupByLibrary.simpleMessage(
      "Sent as a direct message to the teacher",
    ),
    "studentAiActionSending": MessageLookupByLibrary.simpleMessage("Sending"),
    "studentAiActionSent": MessageLookupByLibrary.simpleMessage("Message sent"),
    "studentAiActionSentTo": m218,
    "studentAiActionSentToast": MessageLookupByLibrary.simpleMessage(
      "Message sent",
    ),
    "studentAiAskingAbout": m219,
    "studentAiCode": MessageLookupByLibrary.simpleMessage("Code"),
    "studentAiCopied": MessageLookupByLibrary.simpleMessage("Copied"),
    "studentAiCopyCode": MessageLookupByLibrary.simpleMessage("Copy code"),
    "studentAiDisclaimer": MessageLookupByLibrary.simpleMessage(
      "Answers are AI-generated and may be inaccurate. Double-check important information.",
    ),
    "studentAiEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Ask the AI assistant about your lessons",
    ),
    "studentAiInputHint": MessageLookupByLibrary.simpleMessage(
      "Type your question…",
    ),
    "studentAiInterrupted": MessageLookupByLibrary.simpleMessage(
      "The answer was interrupted.",
    ),
    "studentAiInvalidMessage": MessageLookupByLibrary.simpleMessage(
      "Questions must be 1 to 4000 characters.",
    ),
    "studentAiNewChat": MessageLookupByLibrary.simpleMessage(
      "New conversation",
    ),
    "studentAiOpenLinkFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t open the link",
    ),
    "studentAiRateLimited": m220,
    "studentAiRateLimitedNoTime": MessageLookupByLibrary.simpleMessage(
      "You\'re sending too fast. Please try again in a few minutes.",
    ),
    "studentAiRemoveContext": MessageLookupByLibrary.simpleMessage(
      "Remove lesson context",
    ),
    "studentAiRetry": MessageLookupByLibrary.simpleMessage("Try again"),
    "studentAiSend": MessageLookupByLibrary.simpleMessage("Send"),
    "studentAiStop": MessageLookupByLibrary.simpleMessage("Stop answering"),
    "studentAiStopped": MessageLookupByLibrary.simpleMessage("Stopped"),
    "studentAiThinking": MessageLookupByLibrary.simpleMessage("Answering…"),
    "studentAiTitle": MessageLookupByLibrary.simpleMessage("AI assistant"),
    "studentAiUnavailable": MessageLookupByLibrary.simpleMessage(
      "The AI assistant is temporarily unavailable. Please try again later.",
    ),
    "studentAiYou": MessageLookupByLibrary.simpleMessage("You"),
    "studentAllCoursesCount": m221,
    "studentAllCoursesEmptySubtitle": MessageLookupByLibrary.simpleMessage(
      "You haven\'t enrolled in any courses. Explore the course library to start your learning journey!",
    ),
    "studentAllCoursesEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No courses yet",
    ),
    "studentAllCoursesFilterAll": m222,
    "studentAllCoursesFilterCompleted": m223,
    "studentAllCoursesFilterInProgress": m224,
    "studentAllCoursesNoMatchSubtitle": MessageLookupByLibrary.simpleMessage(
      "Try changing the keyword or status filter.",
    ),
    "studentAllCoursesOverviewLabel": MessageLookupByLibrary.simpleMessage(
      "OVERALL LEARNING PROGRESS",
    ),
    "studentAllCoursesSearchHint": MessageLookupByLibrary.simpleMessage(
      "Search by course or instructor name...",
    ),
    "studentAllCoursesSortProgress": MessageLookupByLibrary.simpleMessage(
      "Highest progress",
    ),
    "studentAllCoursesSortRecent": MessageLookupByLibrary.simpleMessage(
      "Recently studied",
    ),
    "studentAllCoursesSortTitle": MessageLookupByLibrary.simpleMessage(
      "Name A - Z",
    ),
    "studentAllCoursesStatAvgProgress": MessageLookupByLibrary.simpleMessage(
      "Avg. progress",
    ),
    "studentAllCoursesStatTotal": MessageLookupByLibrary.simpleMessage("Total"),
    "studentAssignmentAwaitingGrade": MessageLookupByLibrary.simpleMessage(
      "Awaiting grade",
    ),
    "studentAssignmentCourseFallback": MessageLookupByLibrary.simpleMessage(
      "Class assignment",
    ),
    "studentAssignmentDaysLeft": m225,
    "studentAssignmentDescription": MessageLookupByLibrary.simpleMessage(
      "Description",
    ),
    "studentAssignmentDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Assignment details",
    ),
    "studentAssignmentDueAt": m226,
    "studentAssignmentDueToday": MessageLookupByLibrary.simpleMessage(
      "Due today",
    ),
    "studentAssignmentGradedMessage": MessageLookupByLibrary.simpleMessage(
      "Your teacher has graded this assignment.",
    ),
    "studentAssignmentLateAllowed": MessageLookupByLibrary.simpleMessage(
      "The deadline has passed, but late submissions are still accepted.",
    ),
    "studentAssignmentLateClosed": MessageLookupByLibrary.simpleMessage(
      "The deadline has passed.",
    ),
    "studentAssignmentNoDescription": MessageLookupByLibrary.simpleMessage(
      "No description yet.",
    ),
    "studentAssignmentNoDue": MessageLookupByLibrary.simpleMessage(
      "No due date",
    ),
    "studentAssignmentOpenCourse": MessageLookupByLibrary.simpleMessage(
      "Open course",
    ),
    "studentAssignmentScore": m227,
    "studentAssignmentStatusGraded": MessageLookupByLibrary.simpleMessage(
      "Graded",
    ),
    "studentAssignmentStatusOverdue": MessageLookupByLibrary.simpleMessage(
      "Overdue",
    ),
    "studentAssignmentStatusSubmitted": MessageLookupByLibrary.simpleMessage(
      "Submitted",
    ),
    "studentAssignmentStatusTodo": MessageLookupByLibrary.simpleMessage(
      "To do",
    ),
    "studentAssignmentSubmitOnWeb": MessageLookupByLibrary.simpleMessage(
      "Submit this assignment on the 40Study website. The app does not support submitting yet.",
    ),
    "studentAssignmentSubmittedAt": m228,
    "studentAssignmentSubmittedOnWeb": MessageLookupByLibrary.simpleMessage(
      "Submitted on the web",
    ),
    "studentAssignmentTypeHomework": MessageLookupByLibrary.simpleMessage(
      "Homework",
    ),
    "studentAssignmentTypeLiveCoding": MessageLookupByLibrary.simpleMessage(
      "Live coding",
    ),
    "studentAssignmentTypeProject": MessageLookupByLibrary.simpleMessage(
      "Project",
    ),
    "studentAssignmentWaitingGrade": MessageLookupByLibrary.simpleMessage(
      "Your teacher has not graded it yet.",
    ),
    "studentAssignmentsEmptyHomeMessage": MessageLookupByLibrary.simpleMessage(
      "Great! You have completed all assigned tasks.",
    ),
    "studentAssignmentsEmptyHomeTitle": MessageLookupByLibrary.simpleMessage(
      "No pending assignments",
    ),
    "studentAssignmentsEmptyTab": MessageLookupByLibrary.simpleMessage(
      "No assignments here",
    ),
    "studentAssignmentsHomeTitle": MessageLookupByLibrary.simpleMessage(
      "Assignments to complete",
    ),
    "studentAssignmentsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load assignments",
    ),
    "studentAssignmentsSeeAll": MessageLookupByLibrary.simpleMessage("See all"),
    "studentAssignmentsTabLabel": m229,
    "studentAssignmentsTitle": MessageLookupByLibrary.simpleMessage(
      "Assignments",
    ),
    "studentAttachmentsEmpty": MessageLookupByLibrary.simpleMessage(
      "No documents yet",
    ),
    "studentAttachmentsForbidden": MessageLookupByLibrary.simpleMessage(
      "You do not have permission to access these documents.",
    ),
    "studentAttachmentsLocked": MessageLookupByLibrary.simpleMessage(
      "Complete the required lessons or enroll to access these documents.",
    ),
    "studentAttachmentsOpen": MessageLookupByLibrary.simpleMessage(
      "Open document",
    ),
    "studentAttachmentsOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Could not open this file. Refresh the list and try again.",
    ),
    "studentAttachmentsRefresh": MessageLookupByLibrary.simpleMessage(
      "Refresh documents",
    ),
    "studentAttachmentsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Documents are unavailable. Please try again later.",
    ),
    "studentAttendanceAbsent": MessageLookupByLibrary.simpleMessage("Absent"),
    "studentAttendanceByClass": MessageLookupByLibrary.simpleMessage(
      "By class",
    ),
    "studentAttendanceClassCount": m230,
    "studentAttendanceEmpty": MessageLookupByLibrary.simpleMessage(
      "No attendance records yet.",
    ),
    "studentAttendanceExcused": MessageLookupByLibrary.simpleMessage("Excused"),
    "studentAttendanceLate": MessageLookupByLibrary.simpleMessage("Late"),
    "studentAttendanceLateMinutes": m231,
    "studentAttendanceLoadMore": MessageLookupByLibrary.simpleMessage(
      "Load more",
    ),
    "studentAttendancePresent": MessageLookupByLibrary.simpleMessage("Present"),
    "studentAttendanceRecent": MessageLookupByLibrary.simpleMessage(
      "Recent sessions",
    ),
    "studentAttendanceTitle": MessageLookupByLibrary.simpleMessage(
      "Attendance",
    ),
    "studentAttendanceUnknown": MessageLookupByLibrary.simpleMessage(
      "No data available",
    ),
    "studentBookmarkEmptySubtitle": MessageLookupByLibrary.simpleMessage(
      "Save courses to come back to them later",
    ),
    "studentBookmarkEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No saved courses yet",
    ),
    "studentBookmarkRemoveTooltip": MessageLookupByLibrary.simpleMessage(
      "Remove from saved",
    ),
    "studentBookmarkSwipeHint": MessageLookupByLibrary.simpleMessage(
      "Swipe left to remove",
    ),
    "studentBookmarkTitle": MessageLookupByLibrary.simpleMessage("Saved"),
    "studentBookmarkUntitledCourse": MessageLookupByLibrary.simpleMessage(
      "Course",
    ),
    "studentCalendarNextMonth": MessageLookupByLibrary.simpleMessage(
      "Next month",
    ),
    "studentCalendarPrevMonth": MessageLookupByLibrary.simpleMessage(
      "Previous month",
    ),
    "studentCartActionFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t update the cart. Try again.",
    ),
    "studentCartAdded": MessageLookupByLibrary.simpleMessage("Added to cart"),
    "studentCartAlreadyEnrolled": MessageLookupByLibrary.simpleMessage(
      "You\'re already enrolled in this course",
    ),
    "studentCartChangeClass": MessageLookupByLibrary.simpleMessage(
      "Change class",
    ),
    "studentCartCheckout": MessageLookupByLibrary.simpleMessage("Checkout"),
    "studentCartClearBody": m232,
    "studentCartClearConfirm": MessageLookupByLibrary.simpleMessage(
      "Clear all",
    ),
    "studentCartClearTitle": MessageLookupByLibrary.simpleMessage(
      "Clear the cart?",
    ),
    "studentCartClearTooltip": MessageLookupByLibrary.simpleMessage(
      "Clear cart",
    ),
    "studentCartEmptyBody": MessageLookupByLibrary.simpleMessage(
      "Add courses to pay for them at once.",
    ),
    "studentCartEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Your cart is empty",
    ),
    "studentCartLoadError": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load the cart",
    ),
    "studentCartNeedClass": m233,
    "studentCartNoClass": MessageLookupByLibrary.simpleMessage(
      "No class chosen",
    ),
    "studentCartParentBlocked": MessageLookupByLibrary.simpleMessage(
      "Parent accounts can\'t buy here",
    ),
    "studentCartPickClass": MessageLookupByLibrary.simpleMessage(
      "Choose class",
    ),
    "studentCartRemoveTooltip": MessageLookupByLibrary.simpleMessage(
      "Remove from cart",
    ),
    "studentCartRemoved": MessageLookupByLibrary.simpleMessage(
      "Removed from cart",
    ),
    "studentCartSelfPaced": MessageLookupByLibrary.simpleMessage("Self-paced"),
    "studentCartTitle": MessageLookupByLibrary.simpleMessage("Cart"),
    "studentCartTitleCount": m234,
    "studentCartTooltip": MessageLookupByLibrary.simpleMessage("Cart"),
    "studentCartTooltipCount": m235,
    "studentCartTotalCount": m236,
    "studentCartView": MessageLookupByLibrary.simpleMessage("View cart"),
    "studentCertVerifyCourse": MessageLookupByLibrary.simpleMessage("Course"),
    "studentCertVerifyInvalid": MessageLookupByLibrary.simpleMessage(
      "Invalid certificate or certificate not found.",
    ),
    "studentCertVerifyIssued": m237,
    "studentCertVerifyName": MessageLookupByLibrary.simpleMessage("Learner"),
    "studentCertVerifyNumber": MessageLookupByLibrary.simpleMessage(
      "Certificate number",
    ),
    "studentCertVerifyRequired": MessageLookupByLibrary.simpleMessage(
      "Enter a certificate number.",
    ),
    "studentCertVerifyRevoked": MessageLookupByLibrary.simpleMessage(
      "This certificate has been revoked.",
    ),
    "studentCertVerifySubmit": MessageLookupByLibrary.simpleMessage("Verify"),
    "studentCertVerifyTitle": MessageLookupByLibrary.simpleMessage(
      "Verify certificate",
    ),
    "studentCertVerifyValid": MessageLookupByLibrary.simpleMessage(
      "Valid certificate",
    ),
    "studentCertificateCardTag": MessageLookupByLibrary.simpleMessage(
      "COMPLETION CERTIFICATE",
    ),
    "studentCertificateCourseFallback": MessageLookupByLibrary.simpleMessage(
      "Course",
    ),
    "studentCertificateCourseUnknown": MessageLookupByLibrary.simpleMessage(
      "Could not identify the course. Open the certificate from the course page.",
    ),
    "studentCertificateEmptyCategory": MessageLookupByLibrary.simpleMessage(
      "No certificates in this category yet",
    ),
    "studentCertificateEnrollmentMissing": MessageLookupByLibrary.simpleMessage(
      "No valid enrollment was found for this certificate.",
    ),
    "studentCertificateHeroOverline": MessageLookupByLibrary.simpleMessage(
      "ACADEMIC CREDENTIALS",
    ),
    "studentCertificateHeroTitle": MessageLookupByLibrary.simpleMessage(
      "Certificates & Diplomas",
    ),
    "studentCertificateHeroVerifyNote": MessageLookupByLibrary.simpleMessage(
      "Each certificate has a verifiable certificate number",
    ),
    "studentCertificateInstructor": m238,
    "studentCertificateInvalidBadge": MessageLookupByLibrary.simpleMessage(
      "NO LONGER VALID",
    ),
    "studentCertificateIssuedCount": m239,
    "studentCertificateNotEligible": MessageLookupByLibrary.simpleMessage(
      "Complete the course before requesting a certificate.",
    ),
    "studentCertificateSectionIssued": MessageLookupByLibrary.simpleMessage(
      "Issued certificates",
    ),
    "studentCertificateValidBadge": MessageLookupByLibrary.simpleMessage(
      "VALID",
    ),
    "studentCheckoutBank": MessageLookupByLibrary.simpleMessage(
      "Manual bank transfer",
    ),
    "studentCheckoutBankSub": MessageLookupByLibrary.simpleMessage(
      "Enter the account number and message",
    ),
    "studentCheckoutClass": m240,
    "studentCheckoutCourses": MessageLookupByLibrary.simpleMessage("Courses"),
    "studentCheckoutDiscount": MessageLookupByLibrary.simpleMessage("Discount"),
    "studentCheckoutEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "studentCheckoutFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t create the order. Try again.",
    ),
    "studentCheckoutInProgress": MessageLookupByLibrary.simpleMessage(
      "You already have an unpaid order for this course. Open it in My orders.",
    ),
    "studentCheckoutNotForSale": MessageLookupByLibrary.simpleMessage(
      "A course in this order is no longer for sale",
    ),
    "studentCheckoutNote": MessageLookupByLibrary.simpleMessage("Note"),
    "studentCheckoutNoteHint": MessageLookupByLibrary.simpleMessage("Optional"),
    "studentCheckoutPayWith": MessageLookupByLibrary.simpleMessage("Pay with"),
    "studentCheckoutPlace": MessageLookupByLibrary.simpleMessage("Place order"),
    "studentCheckoutPlacing": MessageLookupByLibrary.simpleMessage(
      "Creating order",
    ),
    "studentCheckoutQr": MessageLookupByLibrary.simpleMessage("Scan VietQR"),
    "studentCheckoutQrSub": MessageLookupByLibrary.simpleMessage(
      "Open your bank app and scan",
    ),
    "studentCheckoutSubtotal": MessageLookupByLibrary.simpleMessage("Subtotal"),
    "studentCheckoutTitle": MessageLookupByLibrary.simpleMessage(
      "Confirm order",
    ),
    "studentCheckoutTotal": MessageLookupByLibrary.simpleMessage("Total"),
    "studentCheckoutTotalShort": MessageLookupByLibrary.simpleMessage("Total"),
    "studentCheckoutVerifying": MessageLookupByLibrary.simpleMessage(
      "A previous payment is still being checked. Try again later.",
    ),
    "studentCheckoutVoucherApplied": m241,
    "studentCheckoutVoucherApply": MessageLookupByLibrary.simpleMessage(
      "Apply",
    ),
    "studentCheckoutVoucherExpired": MessageLookupByLibrary.simpleMessage(
      "This code has expired",
    ),
    "studentCheckoutVoucherFirstOrder": MessageLookupByLibrary.simpleMessage(
      "This code is only for your first order",
    ),
    "studentCheckoutVoucherHint": MessageLookupByLibrary.simpleMessage(
      "Enter code",
    ),
    "studentCheckoutVoucherInactive": MessageLookupByLibrary.simpleMessage(
      "This code is turned off",
    ),
    "studentCheckoutVoucherInvalid": MessageLookupByLibrary.simpleMessage(
      "Invalid discount code",
    ),
    "studentCheckoutVoucherLabel": MessageLookupByLibrary.simpleMessage(
      "Discount code",
    ),
    "studentCheckoutVoucherMin": m242,
    "studentCheckoutVoucherMinNotMet": MessageLookupByLibrary.simpleMessage(
      "The order is below this code\'s minimum",
    ),
    "studentCheckoutVoucherNotApplicable": MessageLookupByLibrary.simpleMessage(
      "This code doesn\'t apply to this order",
    ),
    "studentCheckoutVoucherNotFound": MessageLookupByLibrary.simpleMessage(
      "This code doesn\'t exist",
    ),
    "studentCheckoutVoucherNotStarted": MessageLookupByLibrary.simpleMessage(
      "This code isn\'t active yet",
    ),
    "studentCheckoutVoucherPaymentMethod": MessageLookupByLibrary.simpleMessage(
      "This code can\'t be used with this payment method",
    ),
    "studentCheckoutVoucherPick": MessageLookupByLibrary.simpleMessage(
      "Choose from your vouchers",
    ),
    "studentCheckoutVoucherPoints": MessageLookupByLibrary.simpleMessage(
      "Point vouchers can\'t be used for courses",
    ),
    "studentCheckoutVoucherRemove": MessageLookupByLibrary.simpleMessage(
      "Remove",
    ),
    "studentCheckoutVoucherUsedUp": MessageLookupByLibrary.simpleMessage(
      "This code has run out",
    ),
    "studentCheckoutVoucherUserLimit": MessageLookupByLibrary.simpleMessage(
      "You\'ve used up this code",
    ),
    "studentClassFull": MessageLookupByLibrary.simpleMessage(
      "That class is full. Pick another one.",
    ),
    "studentClassNotOpen": MessageLookupByLibrary.simpleMessage(
      "That class is no longer open. Pick another one.",
    ),
    "studentClassPickerContinue": MessageLookupByLibrary.simpleMessage(
      "Continue",
    ),
    "studentClassPickerEmptyBody": MessageLookupByLibrary.simpleMessage(
      "This course isn\'t taking sign-ups right now.",
    ),
    "studentClassPickerEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No open classes",
    ),
    "studentClassPickerFrom": m243,
    "studentClassPickerFull": MessageLookupByLibrary.simpleMessage("Full"),
    "studentClassPickerJoined": MessageLookupByLibrary.simpleMessage("Joined"),
    "studentClassPickerLoadError": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load classes",
    ),
    "studentClassPickerOpen": MessageLookupByLibrary.simpleMessage("Open"),
    "studentClassPickerSeats": m244,
    "studentClassPickerSubtitle": m245,
    "studentClassPickerTitle": MessageLookupByLibrary.simpleMessage(
      "Choose a class",
    ),
    "studentCodeActual": MessageLookupByLibrary.simpleMessage("Actual"),
    "studentCodeAssignmentNotSubmitted": MessageLookupByLibrary.simpleMessage(
      "Not submitted yet",
    ),
    "studentCodeAssignmentSubmittedAt": m246,
    "studentCodeAutoSaved": m247,
    "studentCodeCompileError": MessageLookupByLibrary.simpleMessage(
      "Compilation error",
    ),
    "studentCodeCompileNote": MessageLookupByLibrary.simpleMessage(
      "Not graded. Fix the error and submit again.",
    ),
    "studentCodeCompileOutput": MessageLookupByLibrary.simpleMessage(
      "Compiler output",
    ),
    "studentCodeCopied": MessageLookupByLibrary.simpleMessage("Copied"),
    "studentCodeCopy": MessageLookupByLibrary.simpleMessage("Copy code"),
    "studentCodeCustomInput": MessageLookupByLibrary.simpleMessage(
      "Run with custom input",
    ),
    "studentCodeCustomInputHint": MessageLookupByLibrary.simpleMessage(
      "Type input…",
    ),
    "studentCodeDifficultyEasy": MessageLookupByLibrary.simpleMessage("Easy"),
    "studentCodeDifficultyHard": MessageLookupByLibrary.simpleMessage("Hard"),
    "studentCodeDifficultyMedium": MessageLookupByLibrary.simpleMessage(
      "Medium",
    ),
    "studentCodeDueAt": m248,
    "studentCodeEditCode": MessageLookupByLibrary.simpleMessage("Edit code"),
    "studentCodeErrArchived": MessageLookupByLibrary.simpleMessage(
      "The class is archived. No more submissions.",
    ),
    "studentCodeErrContestEnded": MessageLookupByLibrary.simpleMessage(
      "Time is up for this contest.",
    ),
    "studentCodeErrContestNotActive": MessageLookupByLibrary.simpleMessage(
      "The contest isn\'t open right now.",
    ),
    "studentCodeErrContestNotJoined": MessageLookupByLibrary.simpleMessage(
      "You haven\'t joined this contest.",
    ),
    "studentCodeErrDeadline": MessageLookupByLibrary.simpleMessage(
      "The deadline has passed.",
    ),
    "studentCodeErrInvalidCode": MessageLookupByLibrary.simpleMessage(
      "Code is empty or too long.",
    ),
    "studentCodeErrJudgeBusy": MessageLookupByLibrary.simpleMessage(
      "Your previous submission is still being graded. Try again shortly.",
    ),
    "studentCodeErrJudgeUnavailable": MessageLookupByLibrary.simpleMessage(
      "The judge is unavailable. Nothing was counted, try again later.",
    ),
    "studentCodeErrLanguage": MessageLookupByLibrary.simpleMessage(
      "This language isn\'t allowed for this exercise.",
    ),
    "studentCodeErrLateClosed": MessageLookupByLibrary.simpleMessage(
      "The late submission window has closed.",
    ),
    "studentCodeErrLessonLocked": MessageLookupByLibrary.simpleMessage(
      "You can\'t do this exercise yet.",
    ),
    "studentCodeErrNetwork": MessageLookupByLibrary.simpleMessage(
      "No connection. Check your network and try again.",
    ),
    "studentCodeErrNoTests": MessageLookupByLibrary.simpleMessage(
      "This exercise has no tests yet. Tell your teacher.",
    ),
    "studentCodeErrNotFound": MessageLookupByLibrary.simpleMessage(
      "Exercise not found.",
    ),
    "studentCodeErrPartnerLocked": MessageLookupByLibrary.simpleMessage(
      "This content is temporarily locked.",
    ),
    "studentCodeErrRateLimited": MessageLookupByLibrary.simpleMessage(
      "Too fast. Wait a moment.",
    ),
    "studentCodeErrRateLimitedWait": m249,
    "studentCodeErrSession": MessageLookupByLibrary.simpleMessage(
      "Your session has expired.",
    ),
    "studentCodeErrUnknown": MessageLookupByLibrary.simpleMessage(
      "Something went wrong. Try again later.",
    ),
    "studentCodeExamples": MessageLookupByLibrary.simpleMessage("Examples"),
    "studentCodeExpected": MessageLookupByLibrary.simpleMessage("Expected"),
    "studentCodeFontSize": MessageLookupByLibrary.simpleMessage("Font size"),
    "studentCodeHintBusyMessage": MessageLookupByLibrary.simpleMessage(
      "Please try again later.",
    ),
    "studentCodeHintBusyTitle": MessageLookupByLibrary.simpleMessage(
      "The assistant is busy",
    ),
    "studentCodeHintButton": MessageLookupByLibrary.simpleMessage("Hint"),
    "studentCodeHintCategoryMemoryLimit": MessageLookupByLibrary.simpleMessage(
      "Memory limit exceeded",
    ),
    "studentCodeHintCategoryRuntime": MessageLookupByLibrary.simpleMessage(
      "Runtime error",
    ),
    "studentCodeHintCategorySyntax": MessageLookupByLibrary.simpleMessage(
      "Syntax error",
    ),
    "studentCodeHintCategoryTimeLimit": MessageLookupByLibrary.simpleMessage(
      "Time limit exceeded",
    ),
    "studentCodeHintCategoryWrongAnswer": MessageLookupByLibrary.simpleMessage(
      "Wrong answer",
    ),
    "studentCodeHintClose": MessageLookupByLibrary.simpleMessage("Close"),
    "studentCodeHintEmptyCode": MessageLookupByLibrary.simpleMessage(
      "Write a few lines of code first, then ask for a hint.",
    ),
    "studentCodeHintFailedTitle": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t get a hint",
    ),
    "studentCodeHintLastSubmission": MessageLookupByLibrary.simpleMessage(
      "Last submission: ",
    ),
    "studentCodeHintLevelClose": MessageLookupByLibrary.simpleMessage(
      "Almost there",
    ),
    "studentCodeHintLevelLight": MessageLookupByLibrary.simpleMessage("Gentle"),
    "studentCodeHintLevelSpecific": MessageLookupByLibrary.simpleMessage(
      "More specific",
    ),
    "studentCodeHintMore": MessageLookupByLibrary.simpleMessage("More detail"),
    "studentCodeHintRateLimitedMessage": MessageLookupByLibrary.simpleMessage(
      "Wait about a minute, then ask again.",
    ),
    "studentCodeHintRateLimitedTitle": MessageLookupByLibrary.simpleMessage(
      "You\'re asking a bit fast",
    ),
    "studentCodeHintThinking": MessageLookupByLibrary.simpleMessage(
      "Looking at your code…",
    ),
    "studentCodeHintTitle": MessageLookupByLibrary.simpleMessage("Hint"),
    "studentCodeHintTooLong": MessageLookupByLibrary.simpleMessage(
      "Your code is over 20,000 characters. Shorten it and ask again.",
    ),
    "studentCodeHistoryBest": MessageLookupByLibrary.simpleMessage(
      "Best score",
    ),
    "studentCodeHistoryCount": MessageLookupByLibrary.simpleMessage(
      "Submissions",
    ),
    "studentCodeHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "No submissions yet",
    ),
    "studentCodeHistoryItemTitle": m250,
    "studentCodeHistoryLate": m251,
    "studentCodeHistoryTests": m252,
    "studentCodeHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "Submission history",
    ),
    "studentCodeInput": MessageLookupByLibrary.simpleMessage("Input"),
    "studentCodeInsertKey": m253,
    "studentCodeJudgeUnavailableNote": MessageLookupByLibrary.simpleMessage(
      "The judge failed. This submission wasn\'t counted, submit again later.",
    ),
    "studentCodeJudging": MessageLookupByLibrary.simpleMessage("Judging…"),
    "studentCodeJudgingHint": MessageLookupByLibrary.simpleMessage(
      "Usually done within 10 seconds.",
    ),
    "studentCodeJudgingSlow": MessageLookupByLibrary.simpleMessage(
      "No result yet. Check your submission history in a few minutes.",
    ),
    "studentCodeLanguage": MessageLookupByLibrary.simpleMessage("Language"),
    "studentCodeLanguageUnavailable": m254,
    "studentCodeLastResult": MessageLookupByLibrary.simpleMessage(
      "View last submission",
    ),
    "studentCodeLatePenalty": m255,
    "studentCodeLeaveExit": MessageLookupByLibrary.simpleMessage("Leave"),
    "studentCodeLeaveMessage": MessageLookupByLibrary.simpleMessage(
      "Your code is saved on this device but not graded.",
    ),
    "studentCodeLeaveStay": MessageLookupByLibrary.simpleMessage("Stay"),
    "studentCodeLeaveTitle": MessageLookupByLibrary.simpleMessage(
      "Leave without submitting?",
    ),
    "studentCodeLessonNotPassed": MessageLookupByLibrary.simpleMessage(
      "Not passed yet",
    ),
    "studentCodeLessonPassed": MessageLookupByLibrary.simpleMessage("Passed"),
    "studentCodeLimits": m256,
    "studentCodeLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load the problem",
    ),
    "studentCodeMemory": MessageLookupByLibrary.simpleMessage("Memory"),
    "studentCodeMs": m257,
    "studentCodeNoLanguage": MessageLookupByLibrary.simpleMessage(
      "This exercise has no auto-graded language.",
    ),
    "studentCodeOpenInEditor": MessageLookupByLibrary.simpleMessage(
      "Open in editor",
    ),
    "studentCodeOutput": MessageLookupByLibrary.simpleMessage("Output"),
    "studentCodeOutputClose": MessageLookupByLibrary.simpleMessage(
      "Close output",
    ),
    "studentCodeOutputCollapse": MessageLookupByLibrary.simpleMessage(
      "Collapse",
    ),
    "studentCodeOutputEmpty": MessageLookupByLibrary.simpleMessage(
      "(no output)",
    ),
    "studentCodeOutputExpand": MessageLookupByLibrary.simpleMessage("Expand"),
    "studentCodePoints": m258,
    "studentCodeQuickKeys": MessageLookupByLibrary.simpleMessage("Quick keys"),
    "studentCodeReplaceConfirm": MessageLookupByLibrary.simpleMessage(
      "Replace",
    ),
    "studentCodeReplaceMessage": MessageLookupByLibrary.simpleMessage(
      "The code in the editor will be replaced by this submission.",
    ),
    "studentCodeReplaceTitle": MessageLookupByLibrary.simpleMessage(
      "Replace current code?",
    ),
    "studentCodeResultSubtitle": m259,
    "studentCodeResultTitle": MessageLookupByLibrary.simpleMessage(
      "Submission result",
    ),
    "studentCodeRoomContinue": MessageLookupByLibrary.simpleMessage(
      "Keep going",
    ),
    "studentCodeRoomDuration": MessageLookupByLibrary.simpleMessage("Duration"),
    "studentCodeRoomEnter": MessageLookupByLibrary.simpleMessage(
      "Enter contest room",
    ),
    "studentCodeRoomFinish": MessageLookupByLibrary.simpleMessage(
      "Finish contest",
    ),
    "studentCodeRoomFinishConfirm": MessageLookupByLibrary.simpleMessage(
      "Finish",
    ),
    "studentCodeRoomFinishMessage": m260,
    "studentCodeRoomFinishMessageAll": m261,
    "studentCodeRoomFinishTitle": MessageLookupByLibrary.simpleMessage(
      "Finish the contest?",
    ),
    "studentCodeRoomFinished": MessageLookupByLibrary.simpleMessage(
      "You have finished this contest",
    ),
    "studentCodeRoomMaxScore": MessageLookupByLibrary.simpleMessage(
      "Max score",
    ),
    "studentCodeRoomMinutes": MessageLookupByLibrary.simpleMessage("min"),
    "studentCodeRoomNotSubmitted": MessageLookupByLibrary.simpleMessage(
      "Not submitted",
    ),
    "studentCodeRoomProblemList": MessageLookupByLibrary.simpleMessage(
      "Problems",
    ),
    "studentCodeRoomProblemMeta": m262,
    "studentCodeRoomProblems": MessageLookupByLibrary.simpleMessage("Problems"),
    "studentCodeRoomRule1": MessageLookupByLibrary.simpleMessage(
      "The clock starts when you tap Start and never pauses.",
    ),
    "studentCodeRoomRule2": MessageLookupByLibrary.simpleMessage(
      "Submit as often as you like; your best score per problem counts.",
    ),
    "studentCodeRoomRule3": MessageLookupByLibrary.simpleMessage(
      "When time is up the attempt ends automatically.",
    ),
    "studentCodeRoomRules": MessageLookupByLibrary.simpleMessage("Rules"),
    "studentCodeRoomScore": MessageLookupByLibrary.simpleMessage(
      "Current score",
    ),
    "studentCodeRoomSolved": MessageLookupByLibrary.simpleMessage("Solved"),
    "studentCodeRoomStart": MessageLookupByLibrary.simpleMessage("Start"),
    "studentCodeRoomTimeLeft": MessageLookupByLibrary.simpleMessage(
      "Time left",
    ),
    "studentCodeRoomTimeUp": MessageLookupByLibrary.simpleMessage("Time is up"),
    "studentCodeRunCustom": MessageLookupByLibrary.simpleMessage("Run"),
    "studentCodeRunSamples": MessageLookupByLibrary.simpleMessage("Run"),
    "studentCodeRunning": MessageLookupByLibrary.simpleMessage("Running"),
    "studentCodeSampleLabel": m263,
    "studentCodeSampleSummary": m264,
    "studentCodeStartWork": MessageLookupByLibrary.simpleMessage("Solve"),
    "studentCodeStatPassed": MessageLookupByLibrary.simpleMessage(
      "Tests passed",
    ),
    "studentCodeStatScore": MessageLookupByLibrary.simpleMessage("Score"),
    "studentCodeStatSlowest": MessageLookupByLibrary.simpleMessage("Slowest"),
    "studentCodeSubmit": MessageLookupByLibrary.simpleMessage("Submit"),
    "studentCodeTabCode": MessageLookupByLibrary.simpleMessage("Code"),
    "studentCodeTabProblem": MessageLookupByLibrary.simpleMessage("Problem"),
    "studentCodeTestCompile": MessageLookupByLibrary.simpleMessage(
      "Not compiled",
    ),
    "studentCodeTestFailed": MessageLookupByLibrary.simpleMessage("Wrong"),
    "studentCodeTestHidden": MessageLookupByLibrary.simpleMessage(
      "Hidden test",
    ),
    "studentCodeTestMemory": MessageLookupByLibrary.simpleMessage(
      "Out of memory",
    ),
    "studentCodeTestNotRun": MessageLookupByLibrary.simpleMessage("Not run"),
    "studentCodeTestPassed": MessageLookupByLibrary.simpleMessage("Passed"),
    "studentCodeTestRuntime": MessageLookupByLibrary.simpleMessage("Crashed"),
    "studentCodeTestTimeout": MessageLookupByLibrary.simpleMessage("Too slow"),
    "studentCodeTestTitle": m265,
    "studentCodeTestcases": MessageLookupByLibrary.simpleMessage("Test cases"),
    "studentCodeTime": MessageLookupByLibrary.simpleMessage("Time"),
    "studentCodeVerdictAccepted": MessageLookupByLibrary.simpleMessage(
      "Accepted",
    ),
    "studentCodeVerdictCompilationError": MessageLookupByLibrary.simpleMessage(
      "Compilation Error",
    ),
    "studentCodeVerdictJudgeUnavailable": MessageLookupByLibrary.simpleMessage(
      "Judge error",
    ),
    "studentCodeVerdictMemoryLimit": MessageLookupByLibrary.simpleMessage(
      "Memory Limit Exceeded",
    ),
    "studentCodeVerdictNoTests": MessageLookupByLibrary.simpleMessage(
      "No tests",
    ),
    "studentCodeVerdictPending": MessageLookupByLibrary.simpleMessage(
      "Judging",
    ),
    "studentCodeVerdictRuntimeError": MessageLookupByLibrary.simpleMessage(
      "Runtime Error",
    ),
    "studentCodeVerdictTimeLimit": MessageLookupByLibrary.simpleMessage(
      "Time Limit Exceeded",
    ),
    "studentCodeVerdictUnknown": MessageLookupByLibrary.simpleMessage(
      "Unknown",
    ),
    "studentCodeVerdictWrongAnswer": MessageLookupByLibrary.simpleMessage(
      "Wrong Answer",
    ),
    "studentCodeViewResult": MessageLookupByLibrary.simpleMessage(
      "View result",
    ),
    "studentCoinBalanceLabel": MessageLookupByLibrary.simpleMessage(
      "Current balance",
    ),
    "studentCoinBonus": m266,
    "studentCoinBuyHistory": MessageLookupByLibrary.simpleMessage(
      "Coin purchases",
    ),
    "studentCoinBuyTitle": MessageLookupByLibrary.simpleMessage("Buy coins"),
    "studentCoinDiscount": m267,
    "studentCoinFeatured": MessageLookupByLibrary.simpleMessage("Popular"),
    "studentCoinGiftAmount": MessageLookupByLibrary.simpleMessage("Coins"),
    "studentCoinGiftChange": MessageLookupByLibrary.simpleMessage("Change"),
    "studentCoinGiftConfirm": MessageLookupByLibrary.simpleMessage("Gift"),
    "studentCoinGiftConfirmText": MessageLookupByLibrary.simpleMessage(
      "Gifts can\'t be undone.",
    ),
    "studentCoinGiftConfirmTitle": m268,
    "studentCoinGiftDoneText": m269,
    "studentCoinGiftDoneTitle": m270,
    "studentCoinGiftFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t send the gift",
    ),
    "studentCoinGiftFriend": MessageLookupByLibrary.simpleMessage("friend"),
    "studentCoinGiftFriendsEmpty": MessageLookupByLibrary.simpleMessage(
      "No friends to gift yet",
    ),
    "studentCoinGiftFriendsFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load friends",
    ),
    "studentCoinGiftInsufficient": m271,
    "studentCoinGiftInvalidAmount": MessageLookupByLibrary.simpleMessage(
      "The gift amount must be greater than 0",
    ),
    "studentCoinGiftMessage": MessageLookupByLibrary.simpleMessage("Message"),
    "studentCoinGiftNewBalance": MessageLookupByLibrary.simpleMessage(
      "New balance",
    ),
    "studentCoinGiftNotEnough": MessageLookupByLibrary.simpleMessage(
      "Not enough coins to gift",
    ),
    "studentCoinGiftPick": MessageLookupByLibrary.simpleMessage(
      "Choose recipient",
    ),
    "studentCoinGiftReceiver": MessageLookupByLibrary.simpleMessage(
      "Recipient",
    ),
    "studentCoinGiftReceiverNotFound": MessageLookupByLibrary.simpleMessage(
      "Recipient not found or the account is locked",
    ),
    "studentCoinGiftRemaining": m272,
    "studentCoinGiftSelf": MessageLookupByLibrary.simpleMessage(
      "You can\'t gift coins to yourself",
    ),
    "studentCoinGiftSubmit": m273,
    "studentCoinGiftTitle": MessageLookupByLibrary.simpleMessage("Gift coins"),
    "studentCoinGiftUncertain": MessageLookupByLibrary.simpleMessage(
      "Not sure the gift went through. Check your balance before sending again.",
    ),
    "studentCoinHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "No coin purchases yet",
    ),
    "studentCoinHistoryFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load coin purchases",
    ),
    "studentCoinHistoryTotal": m274,
    "studentCoinPackagesEmpty": MessageLookupByLibrary.simpleMessage(
      "No coin packages yet",
    ),
    "studentCoinPackagesFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load coin packages",
    ),
    "studentCoinPay": MessageLookupByLibrary.simpleMessage("Pay"),
    "studentCoinPickPackage": MessageLookupByLibrary.simpleMessage(
      "Choose a package",
    ),
    "studentCoinPurchaseFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t start the purchase",
    ),
    "studentCoinStatusCredited": MessageLookupByLibrary.simpleMessage(
      "Credited",
    ),
    "studentCoinsBalance": m275,
    "studentCoinsCancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "studentCoinsConfirm": m276,
    "studentCoinsCost": m277,
    "studentCoinsEmpty": MessageLookupByLibrary.simpleMessage(
      "No transactions yet",
    ),
    "studentCoinsHistory": MessageLookupByLibrary.simpleMessage(
      "Transaction history",
    ),
    "studentCoinsInsufficient": MessageLookupByLibrary.simpleMessage(
      "Not enough coins",
    ),
    "studentCoinsMore": MessageLookupByLibrary.simpleMessage("Load more"),
    "studentCoinsOutOfStock": MessageLookupByLibrary.simpleMessage(
      "Out of stock",
    ),
    "studentCoinsOwned": MessageLookupByLibrary.simpleMessage(
      "You already own this voucher",
    ),
    "studentCoinsPending": MessageLookupByLibrary.simpleMessage(
      "Your previous redemption is still processing. Try again shortly.",
    ),
    "studentCoinsRedeem": MessageLookupByLibrary.simpleMessage("Redeem"),
    "studentCoinsRewards": MessageLookupByLibrary.simpleMessage("Coin rewards"),
    "studentCoinsRewardsEmpty": MessageLookupByLibrary.simpleMessage(
      "No rewards available",
    ),
    "studentCoinsSuccess": MessageLookupByLibrary.simpleMessage(
      "Reward redeemed. View it in My vouchers.",
    ),
    "studentCoinsTitle": MessageLookupByLibrary.simpleMessage("My coins"),
    "studentCoinsTransaction": MessageLookupByLibrary.simpleMessage(
      "Coin transaction",
    ),
    "studentCoinsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Reward unavailable",
    ),
    "studentContestAgendaToday": m278,
    "studentContestAlreadySubmittedBody": MessageLookupByLibrary.simpleMessage(
      "Each participant can submit only once.",
    ),
    "studentContestAnswerPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Your answer…",
    ),
    "studentContestAnswered": m279,
    "studentContestAnswersAt": m280,
    "studentContestAnswersPending": MessageLookupByLibrary.simpleMessage(
      "Answers are published after the contest ends.",
    ),
    "studentContestAutoSubmittedTitle": MessageLookupByLibrary.simpleMessage(
      "Time is up, your answers were submitted",
    ),
    "studentContestAwardCertificate": m281,
    "studentContestAwardPending": MessageLookupByLibrary.simpleMessage(
      "Rank and prizes are available after results are finalized.",
    ),
    "studentContestAwardTitle": MessageLookupByLibrary.simpleMessage(
      "Your award",
    ),
    "studentContestAwardVoucherCode": m282,
    "studentContestBackToContest": MessageLookupByLibrary.simpleMessage(
      "Back to contest",
    ),
    "studentContestBlockClosed": MessageLookupByLibrary.simpleMessage(
      "Registration is closed.",
    ),
    "studentContestBlockCourse": MessageLookupByLibrary.simpleMessage(
      "This contest is only for students of the linked course.",
    ),
    "studentContestBlockFull": MessageLookupByLibrary.simpleMessage(
      "This contest is full.",
    ),
    "studentContestBlockLogin": MessageLookupByLibrary.simpleMessage(
      "Sign in to join this contest.",
    ),
    "studentContestBlockOwner": MessageLookupByLibrary.simpleMessage(
      "You created this contest so you cannot join it.",
    ),
    "studentContestBlockRole": MessageLookupByLibrary.simpleMessage(
      "Only students can join contests.",
    ),
    "studentContestBlockUnknown": MessageLookupByLibrary.simpleMessage(
      "You cannot join this contest right now.",
    ),
    "studentContestCertificateAwarded": MessageLookupByLibrary.simpleMessage(
      "is awarded this certificate for",
    ),
    "studentContestCertificateIssued": m283,
    "studentContestCertificateLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load the certificate",
    ),
    "studentContestCertificateMin": m284,
    "studentContestCertificateNone": MessageLookupByLibrary.simpleMessage(
      "You have no certificate for this contest.",
    ),
    "studentContestCertificateNumber": m285,
    "studentContestCertificateRank": m286,
    "studentContestCertificateTitle": MessageLookupByLibrary.simpleMessage(
      "Contest certificate",
    ),
    "studentContestCodingOnWeb": MessageLookupByLibrary.simpleMessage(
      "Coding contests are done on the 40Study website.",
    ),
    "studentContestContinue": MessageLookupByLibrary.simpleMessage("Continue"),
    "studentContestCourse": m287,
    "studentContestDescription": MessageLookupByLibrary.simpleMessage(
      "Description",
    ),
    "studentContestDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Contest",
    ),
    "studentContestDuration": m288,
    "studentContestEmpty": MessageLookupByLibrary.simpleMessage(
      "No contests yet",
    ),
    "studentContestEmptyFiltered": MessageLookupByLibrary.simpleMessage(
      "No contests in this tab",
    ),
    "studentContestEmptyMine": MessageLookupByLibrary.simpleMessage(
      "You have not joined any contest yet",
    ),
    "studentContestEndsAt": m289,
    "studentContestEnter": MessageLookupByLibrary.simpleMessage("Enter"),
    "studentContestErrorAlreadySubmitted": MessageLookupByLibrary.simpleMessage(
      "You have already submitted.",
    ),
    "studentContestErrorDeadline": MessageLookupByLibrary.simpleMessage(
      "Time is up for this attempt.",
    ),
    "studentContestErrorNotActive": MessageLookupByLibrary.simpleMessage(
      "The contest is not open for taking right now.",
    ),
    "studentContestErrorNotJoined": MessageLookupByLibrary.simpleMessage(
      "You have not registered for this contest.",
    ),
    "studentContestErrorRateLimited": MessageLookupByLibrary.simpleMessage(
      "Too many requests. Please wait a moment.",
    ),
    "studentContestExpiredInfo": MessageLookupByLibrary.simpleMessage(
      "Your time ran out; this attempt was not counted.",
    ),
    "studentContestExpiredTitle": MessageLookupByLibrary.simpleMessage(
      "Time is up",
    ),
    "studentContestHintFill": MessageLookupByLibrary.simpleMessage(
      "Type your answer",
    ),
    "studentContestHintMultiple": MessageLookupByLibrary.simpleMessage(
      "Choose all correct answers",
    ),
    "studentContestHintSingle": MessageLookupByLibrary.simpleMessage(
      "Choose one answer",
    ),
    "studentContestHintTrueFalse": MessageLookupByLibrary.simpleMessage(
      "True or false",
    ),
    "studentContestHintUnsupported": MessageLookupByLibrary.simpleMessage(
      "This question type is not supported in the app and will be left blank.",
    ),
    "studentContestJoin": MessageLookupByLibrary.simpleMessage("Join contest"),
    "studentContestJoinFailed": m290,
    "studentContestKeepWorking": MessageLookupByLibrary.simpleMessage(
      "Keep working",
    ),
    "studentContestLeaderboardEmpty": MessageLookupByLibrary.simpleMessage(
      "No ranked participants yet",
    ),
    "studentContestLeaderboardFinal": MessageLookupByLibrary.simpleMessage(
      "Final ranking",
    ),
    "studentContestLeaderboardHidden": MessageLookupByLibrary.simpleMessage(
      "The leaderboard is shown after the contest ends.",
    ),
    "studentContestLeaderboardLive": MessageLookupByLibrary.simpleMessage(
      "Live ranking, not final yet",
    ),
    "studentContestLeaderboardLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load the leaderboard",
    ),
    "studentContestLeaderboardOpenProfile": m291,
    "studentContestLeaderboardTitle": MessageLookupByLibrary.simpleMessage(
      "Leaderboard",
    ),
    "studentContestLeave": MessageLookupByLibrary.simpleMessage("Leave"),
    "studentContestLeaveBody": MessageLookupByLibrary.simpleMessage(
      "The timer keeps running on the server. You can come back while time remains.",
    ),
    "studentContestLeaveTitle": MessageLookupByLibrary.simpleMessage(
      "Leave the contest?",
    ),
    "studentContestLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load contests",
    ),
    "studentContestLoadMore": MessageLookupByLibrary.simpleMessage("Load more"),
    "studentContestNoAwardFinalized": MessageLookupByLibrary.simpleMessage(
      "Results are final. You did not win a prize this time.",
    ),
    "studentContestNoQuestions": MessageLookupByLibrary.simpleMessage(
      "This contest has no questions.",
    ),
    "studentContestNoResult": MessageLookupByLibrary.simpleMessage(
      "You have not submitted this contest yet.",
    ),
    "studentContestNotFound": MessageLookupByLibrary.simpleMessage(
      "Contest not found.",
    ),
    "studentContestNowMarker": MessageLookupByLibrary.simpleMessage("NOW"),
    "studentContestParticipants": m292,
    "studentContestParticipantsMax": m293,
    "studentContestPhaseActive": MessageLookupByLibrary.simpleMessage(
      "Ongoing",
    ),
    "studentContestPhaseEnded": MessageLookupByLibrary.simpleMessage("Ended"),
    "studentContestPhaseFinalized": MessageLookupByLibrary.simpleMessage(
      "Results out",
    ),
    "studentContestPhaseOther": MessageLookupByLibrary.simpleMessage(
      "Unavailable",
    ),
    "studentContestPhaseUpcoming": MessageLookupByLibrary.simpleMessage(
      "Upcoming",
    ),
    "studentContestPoints": m294,
    "studentContestPreparing": MessageLookupByLibrary.simpleMessage(
      "Preparing questions…",
    ),
    "studentContestPrizeCertificate": MessageLookupByLibrary.simpleMessage(
      "Certificate",
    ),
    "studentContestPrizeRank": m295,
    "studentContestPrizeRankRange": m296,
    "studentContestPrizeVoucher": m297,
    "studentContestPrizes": MessageLookupByLibrary.simpleMessage("Prizes"),
    "studentContestQuestionCount": m298,
    "studentContestQuestionLabel": m299,
    "studentContestRankPending": MessageLookupByLibrary.simpleMessage(
      "Pending",
    ),
    "studentContestReadyBody": MessageLookupByLibrary.simpleMessage(
      "The timer starts when you tap Start and the server keeps the time. When time runs out your answers are submitted automatically. You can submit only once.",
    ),
    "studentContestReadyTitle": MessageLookupByLibrary.simpleMessage(
      "Ready to start?",
    ),
    "studentContestRegisteredMissed": MessageLookupByLibrary.simpleMessage(
      "You registered but did not take the contest in time.",
    ),
    "studentContestRegisteredUpcoming": m300,
    "studentContestResultLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load your result",
    ),
    "studentContestResultPercent": MessageLookupByLibrary.simpleMessage(
      "Percent",
    ),
    "studentContestResultRank": MessageLookupByLibrary.simpleMessage("Rank"),
    "studentContestResultScore": MessageLookupByLibrary.simpleMessage("Score"),
    "studentContestResultTime": MessageLookupByLibrary.simpleMessage("Time"),
    "studentContestResultTitle": MessageLookupByLibrary.simpleMessage(
      "Your result",
    ),
    "studentContestRetrySubmit": MessageLookupByLibrary.simpleMessage(
      "Submit again",
    ),
    "studentContestReviewAccepted": m301,
    "studentContestReviewCorrect": MessageLookupByLibrary.simpleMessage(
      "Correct",
    ),
    "studentContestReviewCorrectOption": MessageLookupByLibrary.simpleMessage(
      "Correct answer",
    ),
    "studentContestReviewExplanation": m302,
    "studentContestReviewNoAnswer": MessageLookupByLibrary.simpleMessage(
      "No answer",
    ),
    "studentContestReviewTitle": MessageLookupByLibrary.simpleMessage(
      "Answers and explanations",
    ),
    "studentContestReviewWrong": MessageLookupByLibrary.simpleMessage(
      "Incorrect",
    ),
    "studentContestReviewYourAnswer": m303,
    "studentContestReviewYourOption": MessageLookupByLibrary.simpleMessage(
      "Your choice",
    ),
    "studentContestSchedule": MessageLookupByLibrary.simpleMessage("Schedule"),
    "studentContestServerScore": m304,
    "studentContestStart": MessageLookupByLibrary.simpleMessage("Start"),
    "studentContestStartFailed": MessageLookupByLibrary.simpleMessage(
      "Could not start the contest",
    ),
    "studentContestStartsAt": m305,
    "studentContestSubmit": MessageLookupByLibrary.simpleMessage("Submit"),
    "studentContestSubmitConfirmBody": m306,
    "studentContestSubmitConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Submit your answers?",
    ),
    "studentContestSubmitFailed": m307,
    "studentContestSubmittedAt": m308,
    "studentContestSubmittedTitle": MessageLookupByLibrary.simpleMessage(
      "Submitted",
    ),
    "studentContestSubmitting": MessageLookupByLibrary.simpleMessage(
      "Submitting…",
    ),
    "studentContestTabActive": MessageLookupByLibrary.simpleMessage("Ongoing"),
    "studentContestTabAll": MessageLookupByLibrary.simpleMessage("All"),
    "studentContestTabEnded": MessageLookupByLibrary.simpleMessage("Ended"),
    "studentContestTabFinalized": MessageLookupByLibrary.simpleMessage(
      "Results out",
    ),
    "studentContestTabMine": MessageLookupByLibrary.simpleMessage(
      "My contests",
    ),
    "studentContestTabUpcoming": MessageLookupByLibrary.simpleMessage(
      "Upcoming",
    ),
    "studentContestTimeLeft": MessageLookupByLibrary.simpleMessage("Time left"),
    "studentContestTimeUp": MessageLookupByLibrary.simpleMessage(
      "Time is up. Submitting your answers…",
    ),
    "studentContestTimeUpRetry": MessageLookupByLibrary.simpleMessage(
      "Time is up. Submit again before the grace period ends.",
    ),
    "studentContestTypeCoding": MessageLookupByLibrary.simpleMessage("Coding"),
    "studentContestTypeQuiz": MessageLookupByLibrary.simpleMessage("Quiz"),
    "studentContestUntil": m309,
    "studentContestViewCertificate": MessageLookupByLibrary.simpleMessage(
      "View certificate",
    ),
    "studentContestViewLeaderboard": MessageLookupByLibrary.simpleMessage(
      "Leaderboard",
    ),
    "studentContestViewResult": MessageLookupByLibrary.simpleMessage(
      "View result",
    ),
    "studentContestYou": MessageLookupByLibrary.simpleMessage("You"),
    "studentContestsTitle": MessageLookupByLibrary.simpleMessage("Contests"),
    "studentCourseAddToCart": MessageLookupByLibrary.simpleMessage(
      "Add to cart",
    ),
    "studentCourseBuyNow": MessageLookupByLibrary.simpleMessage("Buy now"),
    "studentCourseBuyOnWeb": MessageLookupByLibrary.simpleMessage(
      "Buy on the web",
    ),
    "studentCourseCategoryInstructor": m310,
    "studentCourseCertificateDesc": MessageLookupByLibrary.simpleMessage(
      "You\'ve completed every lesson and are eligible for the completion certificate.",
    ),
    "studentCourseCertificateTitle": MessageLookupByLibrary.simpleMessage(
      "Course completion certificate",
    ),
    "studentCourseCollapseAll": MessageLookupByLibrary.simpleMessage(
      "Collapse all",
    ),
    "studentCourseCompletedBadge": MessageLookupByLibrary.simpleMessage(
      "EXCELLENTLY COMPLETED",
    ),
    "studentCourseContentSummary": m311,
    "studentCourseContentTitle": MessageLookupByLibrary.simpleMessage(
      "Course content",
    ),
    "studentCourseDone": MessageLookupByLibrary.simpleMessage("Completed"),
    "studentCourseHeroCompleted": MessageLookupByLibrary.simpleMessage(
      "Completed",
    ),
    "studentCourseHeroInProgress": MessageLookupByLibrary.simpleMessage(
      "In progress",
    ),
    "studentCourseHeroNotStarted": MessageLookupByLibrary.simpleMessage(
      "Not started",
    ),
    "studentCourseHeroStudents": m312,
    "studentCourseIntroFallback": MessageLookupByLibrary.simpleMessage(
      "This course helps you master essential knowledge and skills.",
    ),
    "studentCourseIntroTitle": MessageLookupByLibrary.simpleMessage(
      "Course introduction",
    ),
    "studentCourseMaterialsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Course materials not available yet",
    ),
    "studentCourseNotEligibleHeadline": MessageLookupByLibrary.simpleMessage(
      "Cannot enroll",
    ),
    "studentCourseNotEligibleSubtitle": MessageLookupByLibrary.simpleMessage(
      "Your current account cannot enroll in this course.",
    ),
    "studentCourseNotForSaleHeadline": MessageLookupByLibrary.simpleMessage(
      "No longer for sale",
    ),
    "studentCourseNotForSaleSubtitle": MessageLookupByLibrary.simpleMessage(
      "This course is not accepting new enrollments.",
    ),
    "studentCourseObjectivesTitle": MessageLookupByLibrary.simpleMessage(
      "What you\'ll learn",
    ),
    "studentCoursePaidSubtitle": MessageLookupByLibrary.simpleMessage(
      "Paid course: purchase it on the web. In-app payment is not supported yet.",
    ),
    "studentCourseReport": MessageLookupByLibrary.simpleMessage("Report"),
    "studentCourseSaveTooltip": MessageLookupByLibrary.simpleMessage(
      "Save course",
    ),
    "studentCourseShareUnavailable": MessageLookupByLibrary.simpleMessage(
      "Sharing courses is not available in the app yet",
    ),
    "studentCourseStatCertificateYes": MessageLookupByLibrary.simpleMessage(
      "Yes",
    ),
    "studentCourseStatLessons": MessageLookupByLibrary.simpleMessage("Lessons"),
    "studentCourseStatLevel": MessageLookupByLibrary.simpleMessage("Level"),
    "studentCourseTabContent": MessageLookupByLibrary.simpleMessage(
      "Course content",
    ),
    "studentCourseUnavailableHeadline": MessageLookupByLibrary.simpleMessage(
      "Course unavailable",
    ),
    "studentCourseUnavailableSubtitle": MessageLookupByLibrary.simpleMessage(
      "This course does not exist or has not been published.",
    ),
    "studentCourseUnsaveTooltip": MessageLookupByLibrary.simpleMessage(
      "Remove course from saved",
    ),
    "studentCoursesNoMatchTitle": MessageLookupByLibrary.simpleMessage(
      "No matching courses found",
    ),
    "studentDefaultUserName": MessageLookupByLibrary.simpleMessage("You"),
    "studentDiscussionActionFailed": MessageLookupByLibrary.simpleMessage(
      "Could not update. Please try again.",
    ),
    "studentDiscussionAskQuestion": MessageLookupByLibrary.simpleMessage(
      "Ask a question",
    ),
    "studentDiscussionAuthorUnknown": MessageLookupByLibrary.simpleMessage(
      "User",
    ),
    "studentDiscussionCategoryAll": MessageLookupByLibrary.simpleMessage("All"),
    "studentDiscussionCategoryDesign": MessageLookupByLibrary.simpleMessage(
      "Design",
    ),
    "studentDiscussionCategoryGeneral": MessageLookupByLibrary.simpleMessage(
      "General",
    ),
    "studentDiscussionCategoryLabel": MessageLookupByLibrary.simpleMessage(
      "Category",
    ),
    "studentDiscussionCategoryLearningTips":
        MessageLookupByLibrary.simpleMessage("Learning tips"),
    "studentDiscussionCategoryProgramming":
        MessageLookupByLibrary.simpleMessage("Programming"),
    "studentDiscussionCategoryProject": MessageLookupByLibrary.simpleMessage(
      "Projects",
    ),
    "studentDiscussionCategoryQna": MessageLookupByLibrary.simpleMessage("Q&A"),
    "studentDiscussionCommentFailed": MessageLookupByLibrary.simpleMessage(
      "Could not send the comment. Please try again.",
    ),
    "studentDiscussionCommentHint": MessageLookupByLibrary.simpleMessage(
      "Write a comment...",
    ),
    "studentDiscussionCommentSend": MessageLookupByLibrary.simpleMessage(
      "Send comment",
    ),
    "studentDiscussionCommentsEmpty": MessageLookupByLibrary.simpleMessage(
      "No comments yet.",
    ),
    "studentDiscussionCommentsTitle": m313,
    "studentDiscussionContentLabel": MessageLookupByLibrary.simpleMessage(
      "Content",
    ),
    "studentDiscussionContentRequired": MessageLookupByLibrary.simpleMessage(
      "Please enter content",
    ),
    "studentDiscussionDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "studentDiscussionDeleteCommentMessage":
        MessageLookupByLibrary.simpleMessage("This cannot be undone."),
    "studentDiscussionDeleteCommentTitle": MessageLookupByLibrary.simpleMessage(
      "Delete this comment?",
    ),
    "studentDiscussionDeletePostMessage": MessageLookupByLibrary.simpleMessage(
      "The post and its comments will be removed. This cannot be undone.",
    ),
    "studentDiscussionDeletePostTitle": MessageLookupByLibrary.simpleMessage(
      "Delete this post?",
    ),
    "studentDiscussionDeleted": MessageLookupByLibrary.simpleMessage("Deleted"),
    "studentDiscussionDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Discussion",
    ),
    "studentDiscussionForbidden": MessageLookupByLibrary.simpleMessage(
      "You don\'t have permission to do this.",
    ),
    "studentDiscussionForumEmpty": MessageLookupByLibrary.simpleMessage(
      "No posts yet.",
    ),
    "studentDiscussionForumTitle": MessageLookupByLibrary.simpleMessage(
      "Discussion forum",
    ),
    "studentDiscussionLessonEmpty": MessageLookupByLibrary.simpleMessage(
      "No questions for this lesson yet. Ask the first one!",
    ),
    "studentDiscussionLessonNotFound": MessageLookupByLibrary.simpleMessage(
      "Lesson not found.",
    ),
    "studentDiscussionLessonTab": MessageLookupByLibrary.simpleMessage("Q&A"),
    "studentDiscussionLoadMore": MessageLookupByLibrary.simpleMessage(
      "Load more",
    ),
    "studentDiscussionLoadMoreFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load more.",
    ),
    "studentDiscussionNewPost": MessageLookupByLibrary.simpleMessage(
      "New post",
    ),
    "studentDiscussionNotEnrolled": MessageLookupByLibrary.simpleMessage(
      "Enroll in the course to view and ask questions.",
    ),
    "studentDiscussionNotFound": MessageLookupByLibrary.simpleMessage(
      "This post doesn\'t exist or has been removed.",
    ),
    "studentDiscussionOpenDetail": MessageLookupByLibrary.simpleMessage(
      "View discussion",
    ),
    "studentDiscussionPosted": MessageLookupByLibrary.simpleMessage("Posted"),
    "studentDiscussionRefreshFailed": MessageLookupByLibrary.simpleMessage(
      "Could not refresh; showing previous data.",
    ),
    "studentDiscussionRemoveUpvote": MessageLookupByLibrary.simpleMessage(
      "Remove helpful mark",
    ),
    "studentDiscussionReplyCount": m314,
    "studentDiscussionSubmit": MessageLookupByLibrary.simpleMessage("Post"),
    "studentDiscussionSubmitFailed": MessageLookupByLibrary.simpleMessage(
      "Could not post. Please try again.",
    ),
    "studentDiscussionTitleLabel": MessageLookupByLibrary.simpleMessage(
      "Title",
    ),
    "studentDiscussionTitleTooLong": m315,
    "studentDiscussionTitleTooShort": m316,
    "studentDiscussionUpvote": MessageLookupByLibrary.simpleMessage(
      "Mark as helpful",
    ),
    "studentDiscussionYouDownvoted": MessageLookupByLibrary.simpleMessage(
      "You downvoted",
    ),
    "studentDiscussionYouUpvoted": MessageLookupByLibrary.simpleMessage(
      "You upvoted",
    ),
    "studentEvalActiveTime": MessageLookupByLibrary.simpleMessage(
      "Active time",
    ),
    "studentEvalAvgScore": MessageLookupByLibrary.simpleMessage("Avg score"),
    "studentEvalBandAverage": MessageLookupByLibrary.simpleMessage("Fair"),
    "studentEvalBandExcellent": MessageLookupByLibrary.simpleMessage(
      "Excellent",
    ),
    "studentEvalBandGood": MessageLookupByLibrary.simpleMessage("Good"),
    "studentEvalBandNeedsAttention": MessageLookupByLibrary.simpleMessage(
      "Needs effort",
    ),
    "studentEvalChatMessages": MessageLookupByLibrary.simpleMessage(
      "Chat messages",
    ),
    "studentEvalComponents": MessageLookupByLibrary.simpleMessage("Breakdown"),
    "studentEvalComprehension": MessageLookupByLibrary.simpleMessage(
      "Understanding",
    ),
    "studentEvalCount": MessageLookupByLibrary.simpleMessage(
      "Sessions reviewed",
    ),
    "studentEvalDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Session review",
    ),
    "studentEvalDiscipline": MessageLookupByLibrary.simpleMessage("Discipline"),
    "studentEvalEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Reviews appear after you finish a video or livestream session.",
    ),
    "studentEvalEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No reviews yet",
    ),
    "studentEvalEngagement": MessageLookupByLibrary.simpleMessage("Engagement"),
    "studentEvalEntryHint": MessageLookupByLibrary.simpleMessage(
      "AI feedback after each session",
    ),
    "studentEvalFeedback": MessageLookupByLibrary.simpleMessage("Feedback"),
    "studentEvalFocus": MessageLookupByLibrary.simpleMessage("Focus"),
    "studentEvalLateEarly": MessageLookupByLibrary.simpleMessage(
      "Late / left early",
    ),
    "studentEvalLateEarlyValue": m317,
    "studentEvalMetrics": MessageLookupByLibrary.simpleMessage("Metrics"),
    "studentEvalMinutes": m318,
    "studentEvalMinutesOf": m319,
    "studentEvalNoScore": MessageLookupByLibrary.simpleMessage("N/A"),
    "studentEvalNotFound": MessageLookupByLibrary.simpleMessage(
      "Review not found",
    ),
    "studentEvalOverall": MessageLookupByLibrary.simpleMessage("Overall score"),
    "studentEvalRewinds": MessageLookupByLibrary.simpleMessage("Rewinds"),
    "studentEvalSourceLive": MessageLookupByLibrary.simpleMessage("Livestream"),
    "studentEvalSourceVideo": MessageLookupByLibrary.simpleMessage("Video"),
    "studentEvalTitle": MessageLookupByLibrary.simpleMessage("Session reviews"),
    "studentExerciseAllDone": MessageLookupByLibrary.simpleMessage(
      "Excellent! All done",
    ),
    "studentExerciseEmptySubtitle": MessageLookupByLibrary.simpleMessage(
      "This lesson has no exercises or multiple-choice questions yet",
    ),
    "studentExerciseEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No exercises yet",
    ),
    "studentExerciseIndexLabel": m320,
    "studentExerciseListTitle": m321,
    "studentExerciseLoadFailedSubtitle": MessageLookupByLibrary.simpleMessage(
      "Check your connection and reopen the lesson",
    ),
    "studentExerciseLoadFailedTitle": MessageLookupByLibrary.simpleMessage(
      "Could not load exercises",
    ),
    "studentExerciseNoRequired": MessageLookupByLibrary.simpleMessage(
      "This lesson has no required exercises",
    ),
    "studentExercisePassHint": MessageLookupByLibrary.simpleMessage(
      "Minimum 70% to pass",
    ),
    "studentExercisePassedCount": m322,
    "studentExercisePointsShort": m323,
    "studentExerciseProgress": MessageLookupByLibrary.simpleMessage(
      "Exercise progress",
    ),
    "studentExerciseTimeLimitShort": m324,
    "studentExploreFeaturedBadge": MessageLookupByLibrary.simpleMessage(
      "FEATURED COURSE",
    ),
    "studentExploreLevelAll": MessageLookupByLibrary.simpleMessage(
      "All levels",
    ),
    "studentExploreLoadError": MessageLookupByLibrary.simpleMessage(
      "Unable to load courses",
    ),
    "studentExploreNoMatchSubtitle": MessageLookupByLibrary.simpleMessage(
      "Try another keyword or remove some of the current filters.",
    ),
    "studentExploreNoRating": MessageLookupByLibrary.simpleMessage(
      "No ratings yet",
    ),
    "studentExplorePriceFree": MessageLookupByLibrary.simpleMessage("🎁 Free"),
    "studentExplorePricePaid": MessageLookupByLibrary.simpleMessage("💳 Paid"),
    "studentExploreResetFilters": MessageLookupByLibrary.simpleMessage(
      "Reset filters",
    ),
    "studentExploreSearchHint": MessageLookupByLibrary.simpleMessage(
      "Search courses, instructors, skills...",
    ),
    "studentExploreSortNewest": MessageLookupByLibrary.simpleMessage("Newest"),
    "studentExploreSortPopular": MessageLookupByLibrary.simpleMessage(
      "Most popular",
    ),
    "studentExploreSortPriceHigh": MessageLookupByLibrary.simpleMessage(
      "Price: High to Low",
    ),
    "studentExploreSortPriceLow": MessageLookupByLibrary.simpleMessage(
      "Price: Low to High",
    ),
    "studentExploreSortRating": MessageLookupByLibrary.simpleMessage(
      "Top rated",
    ),
    "studentExtensionApprovedDetail": m325,
    "studentExtensionApprovedTitle": MessageLookupByLibrary.simpleMessage(
      "Extension approved",
    ),
    "studentExtensionCurrentDue": m326,
    "studentExtensionErrorArchived": MessageLookupByLibrary.simpleMessage(
      "The class is archived, so requests are closed",
    ),
    "studentExtensionErrorExists": MessageLookupByLibrary.simpleMessage(
      "You already have a pending request for this assignment",
    ),
    "studentExtensionErrorForbidden": MessageLookupByLibrary.simpleMessage(
      "Only students in this class can request an extension",
    ),
    "studentExtensionErrorGeneric": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t send the request. Try again later.",
    ),
    "studentExtensionErrorNoDeadline": MessageLookupByLibrary.simpleMessage(
      "This assignment has no due date, so no extension is needed",
    ),
    "studentExtensionErrorTooLong": MessageLookupByLibrary.simpleMessage(
      "You can extend at most 30 days after the current due date",
    ),
    "studentExtensionErrorUntil": MessageLookupByLibrary.simpleMessage(
      "The new date must be after the current due date and in the future",
    ),
    "studentExtensionExtendedChip": MessageLookupByLibrary.simpleMessage(
      "Extended",
    ),
    "studentExtensionPendingDetail": m327,
    "studentExtensionPendingTitle": MessageLookupByLibrary.simpleMessage(
      "Extension pending review",
    ),
    "studentExtensionReasonLabel": MessageLookupByLibrary.simpleMessage(
      "Reason",
    ),
    "studentExtensionReasonRequired": MessageLookupByLibrary.simpleMessage(
      "Enter a reason for the extension",
    ),
    "studentExtensionRejectedNoNote": MessageLookupByLibrary.simpleMessage(
      "No note from your teacher. You can request again.",
    ),
    "studentExtensionRejectedNote": m328,
    "studentExtensionRejectedTitle": MessageLookupByLibrary.simpleMessage(
      "Extension declined",
    ),
    "studentExtensionRequestButton": MessageLookupByLibrary.simpleMessage(
      "Request extension",
    ),
    "studentExtensionReviewNote": MessageLookupByLibrary.simpleMessage(
      "Your teacher reviews it in their to-do list. You\'ll be notified of the result.",
    ),
    "studentExtensionSend": MessageLookupByLibrary.simpleMessage("Send"),
    "studentExtensionSent": MessageLookupByLibrary.simpleMessage(
      "Extension request sent",
    ),
    "studentExtensionSheetTitle": MessageLookupByLibrary.simpleMessage(
      "Request an extension",
    ),
    "studentExtensionUntilHint": MessageLookupByLibrary.simpleMessage(
      "Up to 30 days after the current due date",
    ),
    "studentExtensionUntilLabel": MessageLookupByLibrary.simpleMessage(
      "Extend until",
    ),
    "studentFamilyAccepted": MessageLookupByLibrary.simpleMessage(
      "Parent link confirmed.",
    ),
    "studentFamilyEmptySubtitle": MessageLookupByLibrary.simpleMessage(
      "Parents can send a link request from their app to follow your learning progress.",
    ),
    "studentFamilyEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No links yet",
    ),
    "studentFamilyErrorAlreadyActive": MessageLookupByLibrary.simpleMessage(
      "You\'re already linked with this student.",
    ),
    "studentFamilyErrorCircular": MessageLookupByLibrary.simpleMessage(
      "This account is already your parent, so it cannot be linked the other way.",
    ),
    "studentFamilyErrorCooldown": MessageLookupByLibrary.simpleMessage(
      "Your child recently declined or removed the link. Please try again later.",
    ),
    "studentFamilyErrorDailyLimit": MessageLookupByLibrary.simpleMessage(
      "You\'ve reached the maximum number of link requests in 24 hours. Please try again later.",
    ),
    "studentFamilyErrorInvalidStudentDob": MessageLookupByLibrary.simpleMessage(
      "Invalid date of birth: your child must be 3 to 30 years old.",
    ),
    "studentFamilyErrorLinkNotFound": MessageLookupByLibrary.simpleMessage(
      "No active link found.",
    ),
    "studentFamilyErrorLinkSelf": MessageLookupByLibrary.simpleMessage(
      "You can\'t send a link request to yourself.",
    ),
    "studentFamilyErrorMinorCannotUnlink": MessageLookupByLibrary.simpleMessage(
      "You\'re under 18, so you can\'t unlink yourself. Talk to your parent so they can unlink.",
    ),
    "studentFamilyErrorMinorPermissionsLocked":
        MessageLookupByLibrary.simpleMessage(
          "You\'re under 18, so you can\'t turn off your parent\'s access.",
        ),
    "studentFamilyErrorParentRoleRequired":
        MessageLookupByLibrary.simpleMessage(
          "Only parent accounts can send link requests.",
        ),
    "studentFamilyErrorParentRoleRevoked": MessageLookupByLibrary.simpleMessage(
      "The requesting account is no longer a parent account, so it cannot be confirmed.",
    ),
    "studentFamilyErrorPendingExists": MessageLookupByLibrary.simpleMessage(
      "You\'ve already sent a request to this email, please wait for your child to confirm.",
    ),
    "studentFamilyErrorRequestNotFound": MessageLookupByLibrary.simpleMessage(
      "Link request not found.",
    ),
    "studentFamilyErrorRequestNotPending": MessageLookupByLibrary.simpleMessage(
      "This request has already been handled.",
    ),
    "studentFamilyErrorStudentNotFound": MessageLookupByLibrary.simpleMessage(
      "No student account found with this email. Check the email or ask your child to sign up first.",
    ),
    "studentFamilyErrorValidationFailed": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid student email and choose a relationship.",
    ),
    "studentFamilyForbidden": MessageLookupByLibrary.simpleMessage(
      "You don\'t have permission to do this.",
    ),
    "studentFamilyLinkedParentsTitle": MessageLookupByLibrary.simpleMessage(
      "Linked parents",
    ),
    "studentFamilyLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load family link data.",
    ),
    "studentFamilyManagedByParent": MessageLookupByLibrary.simpleMessage(
      "You\'re under 18, so only your parent can unlink.",
    ),
    "studentFamilyNoLinkedParents": MessageLookupByLibrary.simpleMessage(
      "No parents are linked with you yet.",
    ),
    "studentFamilyParentsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load linked parents.",
    ),
    "studentFamilyRateLimited": MessageLookupByLibrary.simpleMessage(
      "You\'re doing that too fast. Please try again in a few minutes.",
    ),
    "studentFamilyRejected": MessageLookupByLibrary.simpleMessage(
      "Link request declined.",
    ),
    "studentFamilyRelationshipGrandparent":
        MessageLookupByLibrary.simpleMessage("Grandparent"),
    "studentFamilyRelationshipGuardian": MessageLookupByLibrary.simpleMessage(
      "Guardian",
    ),
    "studentFamilyRelationshipOther": MessageLookupByLibrary.simpleMessage(
      "Relative",
    ),
    "studentFamilyRelationshipParent": MessageLookupByLibrary.simpleMessage(
      "Parent",
    ),
    "studentFamilyRequestDob": m329,
    "studentFamilyRequestsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load link requests.",
    ),
    "studentFamilyRequestsTitle": MessageLookupByLibrary.simpleMessage(
      "Link requests",
    ),
    "studentFamilyRespondFailed": MessageLookupByLibrary.simpleMessage(
      "Could not process the request. Please try again.",
    ),
    "studentFamilySessionExpired": MessageLookupByLibrary.simpleMessage(
      "Your session has expired, please sign in again.",
    ),
    "studentFamilyTitle": MessageLookupByLibrary.simpleMessage("Family link"),
    "studentFamilyUnlinkConfirmMessage": m330,
    "studentFamilyUnlinkConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Unlink?",
    ),
    "studentFamilyUnlinkFailed": MessageLookupByLibrary.simpleMessage(
      "Could not remove the link. Please try again.",
    ),
    "studentFamilyUnlinkTooltip": MessageLookupByLibrary.simpleMessage(
      "Remove link",
    ),
    "studentFamilyUnlinked": MessageLookupByLibrary.simpleMessage(
      "Parent link removed.",
    ),
    "studentFriendAccept": MessageLookupByLibrary.simpleMessage("Accept"),
    "studentFriendAdd": MessageLookupByLibrary.simpleMessage("Add friend"),
    "studentFriendBlock": MessageLookupByLibrary.simpleMessage("Block"),
    "studentFriendBlockMessage": m331,
    "studentFriendBlockTitle": MessageLookupByLibrary.simpleMessage(
      "Block this user?",
    ),
    "studentFriendBlockedEmpty": MessageLookupByLibrary.simpleMessage(
      "You haven\'t blocked anyone",
    ),
    "studentFriendCancel": MessageLookupByLibrary.simpleMessage(
      "Cancel request",
    ),
    "studentFriendCancelRequest": MessageLookupByLibrary.simpleMessage(
      "Sent · Cancel",
    ),
    "studentFriendDecline": MessageLookupByLibrary.simpleMessage("Decline"),
    "studentFriendDurationDays": m332,
    "studentFriendDurationHours": m333,
    "studentFriendDurationMinutes": m334,
    "studentFriendDurationSeconds": m335,
    "studentFriendEmpty": MessageLookupByLibrary.simpleMessage(
      "You have no friends yet. Find classmates and send them a request.",
    ),
    "studentFriendEmptyFiltered": MessageLookupByLibrary.simpleMessage(
      "No friends match your search",
    ),
    "studentFriendErrorAlreadyFriends": MessageLookupByLibrary.simpleMessage(
      "You are already friends",
    ),
    "studentFriendErrorCooldown": MessageLookupByLibrary.simpleMessage(
      "You can\'t send this person a request right now. Please try again later",
    ),
    "studentFriendErrorCooldownAfter": m336,
    "studentFriendErrorDailyLimit": MessageLookupByLibrary.simpleMessage(
      "You\'ve sent too many requests in the last 24 hours",
    ),
    "studentFriendErrorLimit": MessageLookupByLibrary.simpleMessage(
      "One of you has reached the maximum number of friends",
    ),
    "studentFriendErrorNotAllowed": MessageLookupByLibrary.simpleMessage(
      "You can\'t send a friend request to this person",
    ),
    "studentFriendErrorNotFriends": MessageLookupByLibrary.simpleMessage(
      "You are not friends",
    ),
    "studentFriendErrorPendingLimit": MessageLookupByLibrary.simpleMessage(
      "You have too many pending requests",
    ),
    "studentFriendErrorRateLimited": MessageLookupByLibrary.simpleMessage(
      "You\'re doing that too fast. Please wait about a minute and try again.",
    ),
    "studentFriendErrorRequestExists": MessageLookupByLibrary.simpleMessage(
      "You already sent this person a request",
    ),
    "studentFriendErrorRequestGone": MessageLookupByLibrary.simpleMessage(
      "This request is no longer pending",
    ),
    "studentFriendErrorRole": MessageLookupByLibrary.simpleMessage(
      "Friends are only available for students",
    ),
    "studentFriendErrorSelf": MessageLookupByLibrary.simpleMessage(
      "You can\'t add yourself as a friend",
    ),
    "studentFriendErrorUserNotFound": MessageLookupByLibrary.simpleMessage(
      "User not found",
    ),
    "studentFriendFilterHint": MessageLookupByLibrary.simpleMessage(
      "Search your friends",
    ),
    "studentFriendFindPeople": MessageLookupByLibrary.simpleMessage(
      "Find friends",
    ),
    "studentFriendFriends": MessageLookupByLibrary.simpleMessage("Friends"),
    "studentFriendLoadMore": MessageLookupByLibrary.simpleMessage("Load more"),
    "studentFriendLoadMoreFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load more.",
    ),
    "studentFriendMessage": MessageLookupByLibrary.simpleMessage("Message"),
    "studentFriendMoreActions": MessageLookupByLibrary.simpleMessage(
      "More options",
    ),
    "studentFriendRefreshFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t refresh.",
    ),
    "studentFriendRequestsBadge": m337,
    "studentFriendRequestsIncoming": MessageLookupByLibrary.simpleMessage(
      "Received",
    ),
    "studentFriendRequestsIncomingEmpty": MessageLookupByLibrary.simpleMessage(
      "No friend requests yet",
    ),
    "studentFriendRequestsOutgoing": MessageLookupByLibrary.simpleMessage(
      "Sent",
    ),
    "studentFriendRequestsOutgoingEmpty": MessageLookupByLibrary.simpleMessage(
      "No pending sent requests",
    ),
    "studentFriendRetryStatus": MessageLookupByLibrary.simpleMessage(
      "Reload friendship status",
    ),
    "studentFriendSearchEmpty": MessageLookupByLibrary.simpleMessage(
      "No matching students found",
    ),
    "studentFriendSearchHint": MessageLookupByLibrary.simpleMessage(
      "Search students by name",
    ),
    "studentFriendSearchMinChars": m338,
    "studentFriendThisPerson": MessageLookupByLibrary.simpleMessage(
      "this person",
    ),
    "studentFriendUnblock": MessageLookupByLibrary.simpleMessage("Unblock"),
    "studentFriendUnfriend": MessageLookupByLibrary.simpleMessage("Unfriend"),
    "studentFriendUnfriendMessage": m339,
    "studentFriendUnfriendTitle": MessageLookupByLibrary.simpleMessage(
      "Unfriend?",
    ),
    "studentFriendsTabBlocked": MessageLookupByLibrary.simpleMessage("Blocked"),
    "studentFriendsTabFriends": MessageLookupByLibrary.simpleMessage("Friends"),
    "studentFriendsTabFriendsCount": m340,
    "studentFriendsTabRequests": MessageLookupByLibrary.simpleMessage(
      "Requests",
    ),
    "studentFriendsTabRequestsCount": m341,
    "studentFriendsTabSearch": MessageLookupByLibrary.simpleMessage(
      "Find people",
    ),
    "studentFriendsTitle": MessageLookupByLibrary.simpleMessage("Friends"),
    "studentGoalCategoryCourse": MessageLookupByLibrary.simpleMessage("Course"),
    "studentGoalCategoryExercise": MessageLookupByLibrary.simpleMessage(
      "Exercise",
    ),
    "studentGoalCategoryOther": MessageLookupByLibrary.simpleMessage("Other"),
    "studentGoalCategoryReview": MessageLookupByLibrary.simpleMessage("Review"),
    "studentGoalCategoryStudy": MessageLookupByLibrary.simpleMessage("Study"),
    "studentGoalDelete": MessageLookupByLibrary.simpleMessage("Delete goal"),
    "studentGoalStatusDone": MessageLookupByLibrary.simpleMessage("Completed"),
    "studentGoalStatusInProgress": MessageLookupByLibrary.simpleMessage(
      "In progress",
    ),
    "studentGoalsAddButton": MessageLookupByLibrary.simpleMessage("Add goal"),
    "studentGoalsAddFirst": MessageLookupByLibrary.simpleMessage(
      "Add your first goal",
    ),
    "studentGoalsAddForToday": MessageLookupByLibrary.simpleMessage(
      "Add a new goal for today",
    ),
    "studentGoalsAddHint": MessageLookupByLibrary.simpleMessage(
      "Add a new goal...",
    ),
    "studentGoalsCategoryPrompt": MessageLookupByLibrary.simpleMessage(
      "Category:",
    ),
    "studentGoalsCompletedCount": m342,
    "studentGoalsCustomCategoryHint": MessageLookupByLibrary.simpleMessage(
      "Enter a custom category (e.g. Reading, Project...)",
    ),
    "studentGoalsDayTitle": m343,
    "studentGoalsDoneBadge": m344,
    "studentGoalsEmptyDaySubtitle": MessageLookupByLibrary.simpleMessage(
      "Setting goals helps you focus and study more effectively!",
    ),
    "studentGoalsEmptyDayTitle": MessageLookupByLibrary.simpleMessage(
      "No goals for this day",
    ),
    "studentGoalsEmptySubtitle": MessageLookupByLibrary.simpleMessage(
      "Add a goal to start your day!",
    ),
    "studentGoalsEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No goals yet",
    ),
    "studentGoalsNewHint": MessageLookupByLibrary.simpleMessage(
      "Enter a new study goal...",
    ),
    "studentGoalsQuoteAllDone": MessageLookupByLibrary.simpleMessage(
      "Awesome! You\'ve completed 100% of today\'s goals 🎉",
    ),
    "studentGoalsQuoteEmpty": MessageLookupByLibrary.simpleMessage(
      "Set clear study goals to make today a breakthrough!",
    ),
    "studentGoalsQuoteHalf": MessageLookupByLibrary.simpleMessage(
      "Keep going, you\'re almost done for the day!",
    ),
    "studentGoalsQuoteNone": MessageLookupByLibrary.simpleMessage(
      "Kick off your day with your first goal 🚀",
    ),
    "studentGoalsQuoteStarted": MessageLookupByLibrary.simpleMessage(
      "Great start! Keep up the study energy 💪",
    ),
    "studentGoalsSuggestLesson": MessageLookupByLibrary.simpleMessage(
      "📖 Learn 1 new lesson",
    ),
    "studentGoalsSuggestQuiz": MessageLookupByLibrary.simpleMessage(
      "✍️ Take a quiz",
    ),
    "studentGoalsSuggestReview": MessageLookupByLibrary.simpleMessage(
      "⏱ Review for 30 minutes",
    ),
    "studentGoalsSuggestionPrompt": MessageLookupByLibrary.simpleMessage(
      "Suggestions:",
    ),
    "studentGoalsTodayTitle": MessageLookupByLibrary.simpleMessage(
      "Today\'s goals",
    ),
    "studentGoalsZeroBadge": MessageLookupByLibrary.simpleMessage("0 goals"),
    "studentGradesEmpty": MessageLookupByLibrary.simpleMessage(
      "No grades yet. Grades appear after your teacher marks your work.",
    ),
    "studentGradesGradedBy": m345,
    "studentGradesLatest": MessageLookupByLibrary.simpleMessage("Latest"),
    "studentGradesNoData": MessageLookupByLibrary.simpleMessage(
      "No data available",
    ),
    "studentGradesScore": m346,
    "studentGradesTitle": MessageLookupByLibrary.simpleMessage("My grades"),
    "studentGradesViewClass": MessageLookupByLibrary.simpleMessage(
      "View class",
    ),
    "studentGroupAbout": MessageLookupByLibrary.simpleMessage("About"),
    "studentGroupAdminMenu": MessageLookupByLibrary.simpleMessage(
      "Manage group",
    ),
    "studentGroupAnonymousMember": MessageLookupByLibrary.simpleMessage(
      "Student",
    ),
    "studentGroupApprove": MessageLookupByLibrary.simpleMessage("Approve"),
    "studentGroupApproveMessage": m347,
    "studentGroupApproveTitle": MessageLookupByLibrary.simpleMessage(
      "Approve request?",
    ),
    "studentGroupApprovedToast": MessageLookupByLibrary.simpleMessage(
      "Request approved",
    ),
    "studentGroupBan": MessageLookupByLibrary.simpleMessage("Ban from group"),
    "studentGroupBanMessage": m348,
    "studentGroupBanTitle": MessageLookupByLibrary.simpleMessage("Ban member?"),
    "studentGroupBanned": MessageLookupByLibrary.simpleMessage(
      "Banned members",
    ),
    "studentGroupBannedEmpty": MessageLookupByLibrary.simpleMessage(
      "No banned members",
    ),
    "studentGroupBannedToast": MessageLookupByLibrary.simpleMessage(
      "Member banned",
    ),
    "studentGroupCancelRequest": MessageLookupByLibrary.simpleMessage(
      "Cancel request",
    ),
    "studentGroupCancelRequestMessage": m349,
    "studentGroupCancelRequestTitle": MessageLookupByLibrary.simpleMessage(
      "Cancel join request?",
    ),
    "studentGroupChangeRole": MessageLookupByLibrary.simpleMessage(
      "Change role",
    ),
    "studentGroupChangeRoleTitle": MessageLookupByLibrary.simpleMessage(
      "Choose a role",
    ),
    "studentGroupChat": MessageLookupByLibrary.simpleMessage("Group chat"),
    "studentGroupCreate": MessageLookupByLibrary.simpleMessage("Create group"),
    "studentGroupCreateTitle": MessageLookupByLibrary.simpleMessage(
      "New group",
    ),
    "studentGroupCreatedToast": MessageLookupByLibrary.simpleMessage(
      "Group created",
    ),
    "studentGroupDelete": MessageLookupByLibrary.simpleMessage("Delete group"),
    "studentGroupDeleteConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Confirm deletion",
    ),
    "studentGroupDeleteContinue": MessageLookupByLibrary.simpleMessage(
      "Continue",
    ),
    "studentGroupDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "All members and the group chat will be deleted permanently. This cannot be undone.",
    ),
    "studentGroupDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Delete group?",
    ),
    "studentGroupDeleteTypeName": m350,
    "studentGroupDeletedToast": MessageLookupByLibrary.simpleMessage(
      "Group deleted",
    ),
    "studentGroupEdit": MessageLookupByLibrary.simpleMessage("Edit group"),
    "studentGroupEditTitle": MessageLookupByLibrary.simpleMessage("Edit group"),
    "studentGroupEmptyDiscover": MessageLookupByLibrary.simpleMessage(
      "No groups yet",
    ),
    "studentGroupEmptyFiltered": MessageLookupByLibrary.simpleMessage(
      "No matching groups",
    ),
    "studentGroupEmptyJoined": MessageLookupByLibrary.simpleMessage(
      "You have not joined any group",
    ),
    "studentGroupEmptyOwned": MessageLookupByLibrary.simpleMessage(
      "You have not created any group",
    ),
    "studentGroupErrorAlreadyMember": MessageLookupByLibrary.simpleMessage(
      "You are already a member of this group.",
    ),
    "studentGroupErrorBanned": MessageLookupByLibrary.simpleMessage(
      "You are banned from this group.",
    ),
    "studentGroupErrorForbidden": MessageLookupByLibrary.simpleMessage(
      "You do not have permission to do this.",
    ),
    "studentGroupErrorFull": MessageLookupByLibrary.simpleMessage(
      "This group is full.",
    ),
    "studentGroupErrorInviteNotAllowed": MessageLookupByLibrary.simpleMessage(
      "You can only invite people you have a valid relationship with.",
    ),
    "studentGroupErrorMemberGone": MessageLookupByLibrary.simpleMessage(
      "This person is no longer in the group.",
    ),
    "studentGroupErrorMemberNotBanned": MessageLookupByLibrary.simpleMessage(
      "This person is not banned.",
    ),
    "studentGroupErrorNotMember": MessageLookupByLibrary.simpleMessage(
      "You are no longer a member of this group.",
    ),
    "studentGroupErrorOwnerLeave": MessageLookupByLibrary.simpleMessage(
      "The owner cannot leave the group.",
    ),
    "studentGroupErrorOwnerTarget": MessageLookupByLibrary.simpleMessage(
      "You cannot do this to the group owner.",
    ),
    "studentGroupErrorRequestExists": MessageLookupByLibrary.simpleMessage(
      "You already sent a join request. It is waiting for approval.",
    ),
    "studentGroupErrorRequestGone": MessageLookupByLibrary.simpleMessage(
      "This request has already been handled.",
    ),
    "studentGroupErrorRequestNotFound": MessageLookupByLibrary.simpleMessage(
      "This join request no longer exists.",
    ),
    "studentGroupErrorValidation": MessageLookupByLibrary.simpleMessage(
      "Some information is invalid. Please check again.",
    ),
    "studentGroupFieldDescription": MessageLookupByLibrary.simpleMessage(
      "Description",
    ),
    "studentGroupFieldMaxMembers": MessageLookupByLibrary.simpleMessage(
      "Maximum members",
    ),
    "studentGroupFieldName": MessageLookupByLibrary.simpleMessage("Group name"),
    "studentGroupFieldPrivacy": MessageLookupByLibrary.simpleMessage("Privacy"),
    "studentGroupFieldType": MessageLookupByLibrary.simpleMessage("Group type"),
    "studentGroupFilterAll": MessageLookupByLibrary.simpleMessage("All"),
    "studentGroupFindGroups": MessageLookupByLibrary.simpleMessage(
      "Discover groups",
    ),
    "studentGroupFullNote": MessageLookupByLibrary.simpleMessage(
      "This group is full",
    ),
    "studentGroupInvite": MessageLookupByLibrary.simpleMessage(
      "Invite friends",
    ),
    "studentGroupInviteDone": MessageLookupByLibrary.simpleMessage("Done"),
    "studentGroupInviteEmpty": MessageLookupByLibrary.simpleMessage(
      "You have no friends to invite yet",
    ),
    "studentGroupInviteEmptyFiltered": MessageLookupByLibrary.simpleMessage(
      "No matching friends",
    ),
    "studentGroupInviteLimit": m351,
    "studentGroupInviteRejectedLine": m352,
    "studentGroupInviteResultTitle": MessageLookupByLibrary.simpleMessage(
      "Invite result",
    ),
    "studentGroupInviteSearchHint": MessageLookupByLibrary.simpleMessage(
      "Search your friends",
    ),
    "studentGroupInviteSend": m353,
    "studentGroupInvitedCount": m354,
    "studentGroupJoin": MessageLookupByLibrary.simpleMessage("Join"),
    "studentGroupJoinedToast": MessageLookupByLibrary.simpleMessage(
      "You joined the group",
    ),
    "studentGroupLeave": MessageLookupByLibrary.simpleMessage("Leave group"),
    "studentGroupLeaveMessage": m355,
    "studentGroupLeaveTitle": MessageLookupByLibrary.simpleMessage(
      "Leave group?",
    ),
    "studentGroupLeftToast": MessageLookupByLibrary.simpleMessage(
      "You left the group",
    ),
    "studentGroupLoadMore": MessageLookupByLibrary.simpleMessage("Load more"),
    "studentGroupLoadMoreFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load more.",
    ),
    "studentGroupMaxMembersBelowCount": m356,
    "studentGroupMaxMembersError": m357,
    "studentGroupMemberActions": MessageLookupByLibrary.simpleMessage(
      "Member actions",
    ),
    "studentGroupMemberCount": m358,
    "studentGroupMemberCountMax": m359,
    "studentGroupMembers": MessageLookupByLibrary.simpleMessage("Members"),
    "studentGroupMembersEmpty": MessageLookupByLibrary.simpleMessage(
      "This group has no members",
    ),
    "studentGroupMembersHidden": MessageLookupByLibrary.simpleMessage(
      "Only members can see the member list of a private group.",
    ),
    "studentGroupMineJoined": MessageLookupByLibrary.simpleMessage("Joined"),
    "studentGroupMineOwned": MessageLookupByLibrary.simpleMessage(
      "Created by me",
    ),
    "studentGroupNameError": m360,
    "studentGroupNoDescription": MessageLookupByLibrary.simpleMessage(
      "This group has no description yet.",
    ),
    "studentGroupNotFound": MessageLookupByLibrary.simpleMessage(
      "This group does not exist or you cannot view it.",
    ),
    "studentGroupOwnerNote": MessageLookupByLibrary.simpleMessage(
      "You are the owner. The owner cannot leave the group.",
    ),
    "studentGroupPrivacyLabel": m361,
    "studentGroupPrivacyPrivate": MessageLookupByLibrary.simpleMessage(
      "Private",
    ),
    "studentGroupPrivacyPrivateHint": MessageLookupByLibrary.simpleMessage(
      "Joining needs approval",
    ),
    "studentGroupPrivacyPublic": MessageLookupByLibrary.simpleMessage("Public"),
    "studentGroupPrivacyPublicHint": MessageLookupByLibrary.simpleMessage(
      "Anyone can join",
    ),
    "studentGroupPrivacySecret": MessageLookupByLibrary.simpleMessage("Secret"),
    "studentGroupPrivacySecretHint": MessageLookupByLibrary.simpleMessage(
      "Only invited people can see this group",
    ),
    "studentGroupRefreshFailed": MessageLookupByLibrary.simpleMessage(
      "Could not refresh.",
    ),
    "studentGroupReject": MessageLookupByLibrary.simpleMessage("Reject"),
    "studentGroupRejectAlreadyMember": MessageLookupByLibrary.simpleMessage(
      "already in the group",
    ),
    "studentGroupRejectBanned": MessageLookupByLibrary.simpleMessage(
      "is banned from the group",
    ),
    "studentGroupRejectFull": MessageLookupByLibrary.simpleMessage(
      "group is full",
    ),
    "studentGroupRejectMessage": m362,
    "studentGroupRejectNotAllowed": MessageLookupByLibrary.simpleMessage(
      "no valid relationship to invite",
    ),
    "studentGroupRejectReasonHint": MessageLookupByLibrary.simpleMessage(
      "Reason (optional)",
    ),
    "studentGroupRejectTitle": MessageLookupByLibrary.simpleMessage(
      "Reject request?",
    ),
    "studentGroupRejectUnknown": MessageLookupByLibrary.simpleMessage(
      "could not be invited",
    ),
    "studentGroupRejectedToast": MessageLookupByLibrary.simpleMessage(
      "Request rejected",
    ),
    "studentGroupRemove": MessageLookupByLibrary.simpleMessage(
      "Remove from group",
    ),
    "studentGroupRemoveMessage": m363,
    "studentGroupRemoveTitle": MessageLookupByLibrary.simpleMessage(
      "Remove member?",
    ),
    "studentGroupRemovedToast": MessageLookupByLibrary.simpleMessage(
      "Member removed",
    ),
    "studentGroupRequestCancelledToast": MessageLookupByLibrary.simpleMessage(
      "Join request cancelled",
    ),
    "studentGroupRequestJoin": MessageLookupByLibrary.simpleMessage(
      "Request to join",
    ),
    "studentGroupRequestMessageHint": MessageLookupByLibrary.simpleMessage(
      "Message to the group admins (optional)",
    ),
    "studentGroupRequestSend": MessageLookupByLibrary.simpleMessage(
      "Send request",
    ),
    "studentGroupRequestTitle": MessageLookupByLibrary.simpleMessage(
      "Request to join",
    ),
    "studentGroupRequested": MessageLookupByLibrary.simpleMessage(
      "Request sent, waiting for approval",
    ),
    "studentGroupRequestedToast": MessageLookupByLibrary.simpleMessage(
      "Join request sent",
    ),
    "studentGroupRequests": MessageLookupByLibrary.simpleMessage(
      "Join requests",
    ),
    "studentGroupRequestsEmpty": MessageLookupByLibrary.simpleMessage(
      "No pending requests",
    ),
    "studentGroupRoleAdmin": MessageLookupByLibrary.simpleMessage("Admin"),
    "studentGroupRoleChangedToast": MessageLookupByLibrary.simpleMessage(
      "Role updated",
    ),
    "studentGroupRoleLabel": MessageLookupByLibrary.simpleMessage("Role"),
    "studentGroupRoleMember": MessageLookupByLibrary.simpleMessage("Member"),
    "studentGroupRoleModerator": MessageLookupByLibrary.simpleMessage(
      "Moderator",
    ),
    "studentGroupRoleOwner": MessageLookupByLibrary.simpleMessage("Owner"),
    "studentGroupSave": MessageLookupByLibrary.simpleMessage("Save"),
    "studentGroupSearchHint": MessageLookupByLibrary.simpleMessage(
      "Search groups by name or description",
    ),
    "studentGroupTabDiscover": MessageLookupByLibrary.simpleMessage("Discover"),
    "studentGroupTabMine": MessageLookupByLibrary.simpleMessage("My groups"),
    "studentGroupTypeClass": MessageLookupByLibrary.simpleMessage(
      "Class group",
    ),
    "studentGroupTypeCourse": MessageLookupByLibrary.simpleMessage(
      "Course group",
    ),
    "studentGroupTypeCustom": MessageLookupByLibrary.simpleMessage(
      "Custom group",
    ),
    "studentGroupTypeStudy": MessageLookupByLibrary.simpleMessage(
      "Study group",
    ),
    "studentGroupUnban": MessageLookupByLibrary.simpleMessage("Unban"),
    "studentGroupUnbanMessage": m364,
    "studentGroupUnbanTitle": MessageLookupByLibrary.simpleMessage(
      "Unban member?",
    ),
    "studentGroupUnbannedToast": MessageLookupByLibrary.simpleMessage(
      "Member unbanned",
    ),
    "studentGroupUpdatedToast": MessageLookupByLibrary.simpleMessage(
      "Group updated",
    ),
    "studentGroupViewMembers": MessageLookupByLibrary.simpleMessage(
      "View members",
    ),
    "studentGroupYourRole": m365,
    "studentGroupsTitle": MessageLookupByLibrary.simpleMessage("Study groups"),
    "studentHeaderNotificationsUnread": m366,
    "studentHelpEmailAddress": MessageLookupByLibrary.simpleMessage(
      "support@fortex.edu.vn",
    ),
    "studentHelpEmailOpenFailed": m367,
    "studentHelpUnavailable": MessageLookupByLibrary.simpleMessage(
      "Live chat (Not available yet)",
    ),
    "studentHelpUnavailableDescription": MessageLookupByLibrary.simpleMessage(
      "This feature is not available yet",
    ),
    "studentHomeAchievementPlaceholderSubtitle":
        MessageLookupByLibrary.simpleMessage(
          "See your badges and reward points",
        ),
    "studentHomeAchievementPlaceholderTitle":
        MessageLookupByLibrary.simpleMessage("Hall of achievements"),
    "studentHomeDueSoonTitle": MessageLookupByLibrary.simpleMessage("Due soon"),
    "studentHomeExploreSubtitle": MessageLookupByLibrary.simpleMessage(
      "Discover courses & lessons for you",
    ),
    "studentHomeExploreTitle": MessageLookupByLibrary.simpleMessage(
      "Start learning now!",
    ),
    "studentHomeGoalsAllDone": MessageLookupByLibrary.simpleMessage(
      "All goals completed!",
    ),
    "studentHomeGoalsDoneFallback": MessageLookupByLibrary.simpleMessage(
      "Great! You\'re all done.",
    ),
    "studentHomeGoalsRemaining": m368,
    "studentHomeGoalsSetSubtitle": MessageLookupByLibrary.simpleMessage(
      "Build 1-2 study habits to level up",
    ),
    "studentHomeGoalsSetTitle": MessageLookupByLibrary.simpleMessage(
      "Set today\'s goals",
    ),
    "studentHomeGreetingFallbackName": MessageLookupByLibrary.simpleMessage(
      "there",
    ),
    "studentHomeGreetingTitle": m369,
    "studentHomeNextLessonGoalDesc": m370,
    "studentHomeNextLessonGoalTitle": MessageLookupByLibrary.simpleMessage(
      "Complete the next lesson",
    ),
    "studentHomeNextSessionEyebrow": m371,
    "studentHomeNoSessionSubtitle": MessageLookupByLibrary.simpleMessage(
      "You can review on your own or rest to recharge!",
    ),
    "studentHomeNoSessionTitle": MessageLookupByLibrary.simpleMessage(
      "No sessions today",
    ),
    "studentHomeQuoteTitle": MessageLookupByLibrary.simpleMessage(
      "Today\'s quote",
    ),
    "studentHomeScheduleTodayTitle": MessageLookupByLibrary.simpleMessage(
      "Today\'s schedule",
    ),
    "studentHomeSessionDetails": MessageLookupByLibrary.simpleMessage(
      "View session details",
    ),
    "studentHomeTodayAssignments": m372,
    "studentHomeTodaySessions": m373,
    "studentHomeWeeklyAchievementsTitle": MessageLookupByLibrary.simpleMessage(
      "This week\'s achievements",
    ),
    "studentInstructorAbout": MessageLookupByLibrary.simpleMessage("About"),
    "studentInstructorCourseCount": m374,
    "studentInstructorCoursesOf": m375,
    "studentInstructorCoursesTitle": MessageLookupByLibrary.simpleMessage(
      "Instructor\'s courses",
    ),
    "studentInstructorDepartment": MessageLookupByLibrary.simpleMessage(
      "Department",
    ),
    "studentInstructorDurationHoursMinutes": m376,
    "studentInstructorDurationMinutes": m377,
    "studentInstructorEducation": MessageLookupByLibrary.simpleMessage(
      "Education",
    ),
    "studentInstructorExperience": MessageLookupByLibrary.simpleMessage(
      "Experience",
    ),
    "studentInstructorExperienceYears": m378,
    "studentInstructorFallbackName": MessageLookupByLibrary.simpleMessage(
      "Instructor",
    ),
    "studentInstructorFree": MessageLookupByLibrary.simpleMessage("Free"),
    "studentInstructorJoinedSince": m379,
    "studentInstructorLessons": m380,
    "studentInstructorLevelAdvanced": MessageLookupByLibrary.simpleMessage(
      "Advanced",
    ),
    "studentInstructorLevelBeginner": MessageLookupByLibrary.simpleMessage(
      "Beginner",
    ),
    "studentInstructorLevelIntermediate": MessageLookupByLibrary.simpleMessage(
      "Intermediate",
    ),
    "studentInstructorLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load the instructor profile",
    ),
    "studentInstructorNoCourses": MessageLookupByLibrary.simpleMessage(
      "This instructor has no published courses yet.",
    ),
    "studentInstructorNoRating": MessageLookupByLibrary.simpleMessage("N/A"),
    "studentInstructorNotFound": MessageLookupByLibrary.simpleMessage(
      "This instructor could not be found.",
    ),
    "studentInstructorPrice": m381,
    "studentInstructorProfileHidden": MessageLookupByLibrary.simpleMessage(
      "This instructor has hidden their personal information. You can still view their courses.",
    ),
    "studentInstructorProfileTitle": MessageLookupByLibrary.simpleMessage(
      "Instructor profile",
    ),
    "studentInstructorReviewCount": m382,
    "studentInstructorReviewCourse": m383,
    "studentInstructorReviewsEmpty": MessageLookupByLibrary.simpleMessage(
      "This instructor has no reviews yet.",
    ),
    "studentInstructorReviewsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load reviews.",
    ),
    "studentInstructorReviewsLoadMore": MessageLookupByLibrary.simpleMessage(
      "Show more reviews",
    ),
    "studentInstructorReviewsNoData": MessageLookupByLibrary.simpleMessage(
      "No data yet. Reviews are shown on each course page.",
    ),
    "studentInstructorReviewsTitle": MessageLookupByLibrary.simpleMessage(
      "Student reviews",
    ),
    "studentInstructorSeeAll": MessageLookupByLibrary.simpleMessage("See all"),
    "studentInstructorSpecialization": MessageLookupByLibrary.simpleMessage(
      "Specialization",
    ),
    "studentInstructorStatCourses": MessageLookupByLibrary.simpleMessage(
      "Courses",
    ),
    "studentInstructorStatRating": MessageLookupByLibrary.simpleMessage(
      "Avg. rating",
    ),
    "studentInstructorStatReviews": MessageLookupByLibrary.simpleMessage(
      "Reviews",
    ),
    "studentInstructorStatStudents": MessageLookupByLibrary.simpleMessage(
      "Students",
    ),
    "studentInstructorStudentCount": m384,
    "studentInstructorVerified": MessageLookupByLibrary.simpleMessage(
      "Verified",
    ),
    "studentInstructorViewPage": MessageLookupByLibrary.simpleMessage(
      "View instructor page",
    ),
    "studentLeaderboardAllTime": MessageLookupByLibrary.simpleMessage(
      "All time",
    ),
    "studentLeaderboardAnonymous": MessageLookupByLibrary.simpleMessage(
      "Anonymous learner",
    ),
    "studentLeaderboardClassUnranked": MessageLookupByLibrary.simpleMessage(
      "Your rank is unavailable in the top 100 for this class.",
    ),
    "studentLeaderboardClassesError": MessageLookupByLibrary.simpleMessage(
      "Could not load class choices.",
    ),
    "studentLeaderboardEmpty": MessageLookupByLibrary.simpleMessage(
      "No learners on this leaderboard yet.",
    ),
    "studentLeaderboardGlobal": MessageLookupByLibrary.simpleMessage(
      "All students",
    ),
    "studentLeaderboardMonthly": MessageLookupByLibrary.simpleMessage("Month"),
    "studentLeaderboardMyRank": MessageLookupByLibrary.simpleMessage("My rank"),
    "studentLeaderboardMyRankError": MessageLookupByLibrary.simpleMessage(
      "Could not load your rank.",
    ),
    "studentLeaderboardPoints": m385,
    "studentLeaderboardPointsCount": m386,
    "studentLeaderboardRank": m387,
    "studentLeaderboardRankShort": MessageLookupByLibrary.simpleMessage("Rank"),
    "studentLeaderboardScope": MessageLookupByLibrary.simpleMessage("Scope"),
    "studentLeaderboardTitle": MessageLookupByLibrary.simpleMessage(
      "Leaderboard",
    ),
    "studentLeaderboardTopLimit": MessageLookupByLibrary.simpleMessage(
      "Showing up to 100 learners.",
    ),
    "studentLeaderboardUnavailable": MessageLookupByLibrary.simpleMessage(
      "This leaderboard is unavailable or you no longer have access.",
    ),
    "studentLeaderboardUnranked": MessageLookupByLibrary.simpleMessage(
      "No rank data for this period.",
    ),
    "studentLeaderboardWeekly": MessageLookupByLibrary.simpleMessage("Week"),
    "studentLearningCategory": MessageLookupByLibrary.simpleMessage(
      "MODULES & COURSES",
    ),
    "studentLearningEmptyAll": MessageLookupByLibrary.simpleMessage(
      "No courses.",
    ),
    "studentLearningEmptyCompleted": MessageLookupByLibrary.simpleMessage(
      "You haven\'t completed any courses yet.",
    ),
    "studentLearningEmptyInProgress": MessageLookupByLibrary.simpleMessage(
      "No courses in progress.",
    ),
    "studentLearningEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Explore courses that suit you.",
    ),
    "studentLearningEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "You haven\'t joined any courses yet",
    ),
    "studentLearningEmptyUpcoming": MessageLookupByLibrary.simpleMessage(
      "No upcoming courses.",
    ),
    "studentLearningExploreCourses": MessageLookupByLibrary.simpleMessage(
      "Explore courses",
    ),
    "studentLearningLoadError": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load your learning content",
    ),
    "studentLearningMyCourses": MessageLookupByLibrary.simpleMessage(
      "My courses",
    ),
    "studentLearningRecent": MessageLookupByLibrary.simpleMessage("Recent"),
    "studentLearningRecommended": MessageLookupByLibrary.simpleMessage(
      "Recommended for you",
    ),
    "studentLearningRefreshFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t refresh. Showing previously loaded courses.",
    ),
    "studentLearningShortcutExplore": MessageLookupByLibrary.simpleMessage(
      "Explore",
    ),
    "studentLearningShortcutSearch": MessageLookupByLibrary.simpleMessage(
      "Find courses",
    ),
    "studentLearningStatCompleted": MessageLookupByLibrary.simpleMessage(
      "completed",
    ),
    "studentLearningStatInProgress": MessageLookupByLibrary.simpleMessage(
      "in progress",
    ),
    "studentLearningStatLessonsDone": MessageLookupByLibrary.simpleMessage(
      "lessons done",
    ),
    "studentLearningStreakActivityAttendance":
        MessageLookupByLibrary.simpleMessage("attend a class session"),
    "studentLearningStreakActivityLesson": MessageLookupByLibrary.simpleMessage(
      "work on a lesson or watch its video",
    ),
    "studentLearningStreakActivityLive": MessageLookupByLibrary.simpleMessage(
      "join a live session",
    ),
    "studentLearningStreakActivitySession":
        MessageLookupByLibrary.simpleMessage("open the lesson player"),
    "studentLearningStreakActivitySubmission":
        MessageLookupByLibrary.simpleMessage("submit an assignment"),
    "studentLearningStreakAtRiskBody": m388,
    "studentLearningStreakAtRiskTitle": MessageLookupByLibrary.simpleMessage(
      "You haven\'t studied today",
    ),
    "studentLearningStreakDayActive": m389,
    "studentLearningStreakDayInactive": m390,
    "studentLearningStreakDaysInRow": MessageLookupByLibrary.simpleMessage(
      "days in a row",
    ),
    "studentLearningStreakFreezeScope": m391,
    "studentLearningStreakGentle": m392,
    "studentLearningStreakHomeAtRiskSubtitle":
        MessageLookupByLibrary.simpleMessage(
          "Study one lesson before midnight to keep it",
        ),
    "studentLearningStreakHomeAtRiskTitle": m393,
    "studentLearningStreakLongest": m394,
    "studentLearningStreakSemantics": m395,
    "studentLearningStreakStrongBody": m396,
    "studentLearningStreakStrongTitle": MessageLookupByLibrary.simpleMessage(
      "Long time no see",
    ),
    "studentLearningStreakStudyNow": MessageLookupByLibrary.simpleMessage(
      "Study now",
    ),
    "studentLearningStreakToday": MessageLookupByLibrary.simpleMessage("Today"),
    "studentLearningStreakWeekdayPattern": MessageLookupByLibrary.simpleMessage(
      "E",
    ),
    "studentLearningStreakWhatCounts": MessageLookupByLibrary.simpleMessage(
      "What counts as a study day?",
    ),
    "studentLearningStreakWhatCountsBody": m397,
    "studentLearningTitle": MessageLookupByLibrary.simpleMessage("My learning"),
    "studentLessonCloseButton": MessageLookupByLibrary.simpleMessage("Close"),
    "studentLessonCongratsTitle": MessageLookupByLibrary.simpleMessage(
      "Congratulations!",
    ),
    "studentLessonContentDescriptionTitle":
        MessageLookupByLibrary.simpleMessage("About this lesson"),
    "studentLessonContentEmpty": MessageLookupByLibrary.simpleMessage(
      "This lesson has no content yet",
    ),
    "studentLessonContentOutlineTitle": MessageLookupByLibrary.simpleMessage(
      "Lesson outline",
    ),
    "studentLessonContentPartCount": m398,
    "studentLessonContentProgressLabel": m399,
    "studentLessonContentSectionLessonBadge": m400,
    "studentLessonContentStatusCompleted": MessageLookupByLibrary.simpleMessage(
      "Completed",
    ),
    "studentLessonContentStatusInProgress":
        MessageLookupByLibrary.simpleMessage("In progress"),
    "studentLessonContentTotalDuration": m401,
    "studentLessonContentTypeArticle": MessageLookupByLibrary.simpleMessage(
      "Article",
    ),
    "studentLessonContentTypeExercise": MessageLookupByLibrary.simpleMessage(
      "Exercise",
    ),
    "studentLessonContentTypeLivestream": MessageLookupByLibrary.simpleMessage(
      "Live",
    ),
    "studentLessonContentTypeOther": MessageLookupByLibrary.simpleMessage(
      "Content",
    ),
    "studentLessonContentTypeQuiz": MessageLookupByLibrary.simpleMessage(
      "Quiz",
    ),
    "studentLessonContentTypeVideo": MessageLookupByLibrary.simpleMessage(
      "Video",
    ),
    "studentLessonContentViewed": MessageLookupByLibrary.simpleMessage(
      "Viewed",
    ),
    "studentLessonCount": m402,
    "studentLessonCountShort": m403,
    "studentLessonCounterLabel": MessageLookupByLibrary.simpleMessage("Lesson"),
    "studentLessonCourseCompleted": MessageLookupByLibrary.simpleMessage(
      "You have completed the course!",
    ),
    "studentLessonCourseCompletedWithCertificate":
        MessageLookupByLibrary.simpleMessage(
          "You have completed the course!\n\nTap \"View Certificate\" to get your certificate.",
        ),
    "studentLessonCourseStart": MessageLookupByLibrary.simpleMessage(
      "Course start",
    ),
    "studentLessonDoExercises": MessageLookupByLibrary.simpleMessage(
      "Do exercises",
    ),
    "studentLessonDocumentDownloadUnavailable":
        MessageLookupByLibrary.simpleMessage("Download not available yet"),
    "studentLessonDocumentsEmptySubtitle": MessageLookupByLibrary.simpleMessage(
      "Lesson attachments are not available in the app yet.",
    ),
    "studentLessonDocumentsEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No documents for this lesson yet",
    ),
    "studentLessonDocumentsPreviewBanner": MessageLookupByLibrary.simpleMessage(
      "Sample data (demo): no real files, downloads are not supported.",
    ),
    "studentLessonFinish": MessageLookupByLibrary.simpleMessage("Finish"),
    "studentLessonIndexedTitle": m404,
    "studentLessonItemCurrent": MessageLookupByLibrary.simpleMessage(
      "Studying",
    ),
    "studentLessonKeepWatching": MessageLookupByLibrary.simpleMessage(
      "Keep watching",
    ),
    "studentLessonLockNotEnrolled": MessageLookupByLibrary.simpleMessage(
      "Enroll to unlock",
    ),
    "studentLessonLockPrevious": MessageLookupByLibrary.simpleMessage(
      "Finish the previous lesson to unlock",
    ),
    "studentLessonNextLesson": MessageLookupByLibrary.simpleMessage(
      "Next lesson",
    ),
    "studentLessonNotCompleted": MessageLookupByLibrary.simpleMessage(
      "Lesson not completed. Watch the full video and complete the quizzes required by the course.",
    ),
    "studentLessonPreviewEmpty": MessageLookupByLibrary.simpleMessage(
      "This lesson has no preview content.",
    ),
    "studentLessonPreviewFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load the preview content.",
    ),
    "studentLessonPreviewNote": MessageLookupByLibrary.simpleMessage(
      "Preview mode: progress isn\'t saved.",
    ),
    "studentLessonPrevious": MessageLookupByLibrary.simpleMessage("Previous"),
    "studentLessonPreviousLesson": MessageLookupByLibrary.simpleMessage(
      "Previous lesson",
    ),
    "studentLessonQuizIncompleteMessage": m405,
    "studentLessonQuizIncompleteTitle": MessageLookupByLibrary.simpleMessage(
      "Exercises not finished",
    ),
    "studentLessonSkip": MessageLookupByLibrary.simpleMessage("Skip"),
    "studentLessonSubContents": m406,
    "studentLessonTabContent": MessageLookupByLibrary.simpleMessage("Content"),
    "studentLessonTabDocuments": MessageLookupByLibrary.simpleMessage(
      "Documents",
    ),
    "studentLessonTabExercises": MessageLookupByLibrary.simpleMessage(
      "Exercises",
    ),
    "studentLessonTabNotes": MessageLookupByLibrary.simpleMessage("Notes"),
    "studentLessonTrial": MessageLookupByLibrary.simpleMessage("Free preview"),
    "studentLessonVideoUnwatchedMessage": MessageLookupByLibrary.simpleMessage(
      "You have not watched the video as required by the course.\n\nAre you sure you want to go to the next lesson?",
    ),
    "studentLessonVideoUnwatchedTitle": MessageLookupByLibrary.simpleMessage(
      "Video not finished",
    ),
    "studentLessonsProgressShort": m407,
    "studentLiveAudioActive": MessageLookupByLibrary.simpleMessage(
      "You can hear the teacher\'s audio",
    ),
    "studentLiveBackButton": MessageLookupByLibrary.simpleMessage("Go back"),
    "studentLiveCameraTurnOff": MessageLookupByLibrary.simpleMessage(
      "Turn off camera",
    ),
    "studentLiveCameraTurnOn": MessageLookupByLibrary.simpleMessage(
      "Turn on camera",
    ),
    "studentLiveChatEmpty": MessageLookupByLibrary.simpleMessage(
      "No messages yet. Say hi to the class!",
    ),
    "studentLiveChatHint": MessageLookupByLibrary.simpleMessage(
      "Message the class…",
    ),
    "studentLiveChatLoadError": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load the chat.",
    ),
    "studentLiveChatLoadOlder": MessageLookupByLibrary.simpleMessage(
      "Load older messages",
    ),
    "studentLiveChatPinned": MessageLookupByLibrary.simpleMessage("Pinned"),
    "studentLiveChatRepeated": MessageLookupByLibrary.simpleMessage(
      "You just sent this message.",
    ),
    "studentLiveChatSend": MessageLookupByLibrary.simpleMessage("Send"),
    "studentLiveChatSending": MessageLookupByLibrary.simpleMessage("Sending…"),
    "studentLiveChatTooLong": m408,
    "studentLiveChatUnknownSender": MessageLookupByLibrary.simpleMessage(
      "Class member",
    ),
    "studentLiveChatYou": MessageLookupByLibrary.simpleMessage("You"),
    "studentLiveCloseChat": MessageLookupByLibrary.simpleMessage("Close chat"),
    "studentLiveCloseWhiteboard": MessageLookupByLibrary.simpleMessage(
      "Close whiteboard",
    ),
    "studentLiveConnecting": MessageLookupByLibrary.simpleMessage(
      "Connecting to the classroom…",
    ),
    "studentLiveDisconnected": MessageLookupByLibrary.simpleMessage(
      "You were disconnected from the classroom.",
    ),
    "studentLiveEndedBody": MessageLookupByLibrary.simpleMessage(
      "Thanks for joining. The teacher has ended this class.",
    ),
    "studentLiveEndedTitle": MessageLookupByLibrary.simpleMessage(
      "The class has ended",
    ),
    "studentLiveErrorCancelled": MessageLookupByLibrary.simpleMessage(
      "This class has been cancelled.",
    ),
    "studentLiveErrorConnectFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t connect to the classroom. Check your network and try again.",
    ),
    "studentLiveErrorDuplicate": MessageLookupByLibrary.simpleMessage(
      "You joined this class on another device.",
    ),
    "studentLiveErrorEnded": MessageLookupByLibrary.simpleMessage(
      "This class has ended.",
    ),
    "studentLiveErrorFull": MessageLookupByLibrary.simpleMessage(
      "The classroom is full. Please try again later.",
    ),
    "studentLiveErrorKicked": MessageLookupByLibrary.simpleMessage(
      "The teacher removed you from this class.",
    ),
    "studentLiveErrorNotFound": MessageLookupByLibrary.simpleMessage(
      "This class could not be found.",
    ),
    "studentLiveErrorNotMember": MessageLookupByLibrary.simpleMessage(
      "You are not in the class for this session.",
    ),
    "studentLiveErrorNotStarted": MessageLookupByLibrary.simpleMessage(
      "The class hasn\'t started yet. Come back when the teacher starts it.",
    ),
    "studentLiveErrorUnavailable": MessageLookupByLibrary.simpleMessage(
      "Live classes are not available right now. Please try again later.",
    ),
    "studentLiveExitFullscreen": MessageLookupByLibrary.simpleMessage(
      "Exit full screen",
    ),
    "studentLiveFullscreen": MessageLookupByLibrary.simpleMessage(
      "Full screen",
    ),
    "studentLiveJoinButton": MessageLookupByLibrary.simpleMessage(
      "Join live class",
    ),
    "studentLiveKickedConfirm": MessageLookupByLibrary.simpleMessage("OK"),
    "studentLiveKickedTitle": MessageLookupByLibrary.simpleMessage(
      "You left the class",
    ),
    "studentLiveLeaveButton": MessageLookupByLibrary.simpleMessage(
      "Leave class",
    ),
    "studentLiveLoading": MessageLookupByLibrary.simpleMessage(
      "Joining the class…",
    ),
    "studentLiveMicTurnOff": MessageLookupByLibrary.simpleMessage(
      "Turn off microphone",
    ),
    "studentLiveMicTurnOn": MessageLookupByLibrary.simpleMessage(
      "Turn on microphone",
    ),
    "studentLiveNowTitle": MessageLookupByLibrary.simpleMessage("Live now"),
    "studentLiveOpenChat": MessageLookupByLibrary.simpleMessage("Open chat"),
    "studentLiveParticipantCount": m409,
    "studentLiveParticipantYou": m410,
    "studentLiveParticipantsRolesUnavailable":
        MessageLookupByLibrary.simpleMessage(
          "Couldn\'t load roles. Showing names only.",
        ),
    "studentLiveParticipantsTitle": m411,
    "studentLivePublishFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t turn on the device. Please try again.",
    ),
    "studentLivePublishGranted": MessageLookupByLibrary.simpleMessage(
      "The teacher allowed you to speak. You can turn on your microphone.",
    ),
    "studentLivePublishOsDenied": MessageLookupByLibrary.simpleMessage(
      "The app has no microphone/camera permission. Open Settings to allow it.",
    ),
    "studentLivePublishRevoked": MessageLookupByLibrary.simpleMessage(
      "The teacher turned off your permission to broadcast.",
    ),
    "studentLiveReconnectButton": MessageLookupByLibrary.simpleMessage(
      "Reconnect",
    ),
    "studentLiveReconnecting": MessageLookupByLibrary.simpleMessage(
      "Connection lost, reconnecting…",
    ),
    "studentLiveRecordingFailed": MessageLookupByLibrary.simpleMessage(
      "Recording failed",
    ),
    "studentLiveRecordingItem": m412,
    "studentLiveRecordingProcessing": MessageLookupByLibrary.simpleMessage(
      "Recording is processing",
    ),
    "studentLiveRecordingUnavailable": MessageLookupByLibrary.simpleMessage(
      "This recording can\'t be played right now.",
    ),
    "studentLiveRecordingsEmpty": MessageLookupByLibrary.simpleMessage(
      "No recordings yet",
    ),
    "studentLiveRecordingsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load recordings.",
    ),
    "studentLiveRecordingsTitle": MessageLookupByLibrary.simpleMessage(
      "Class recordings",
    ),
    "studentLiveRoleAssistant": MessageLookupByLibrary.simpleMessage(
      "Assistant",
    ),
    "studentLiveRoleTeacher": MessageLookupByLibrary.simpleMessage("Teacher"),
    "studentLiveRoomTitle": MessageLookupByLibrary.simpleMessage("Live class"),
    "studentLiveScreenShareLabel": m413,
    "studentLiveSelfPreview": MessageLookupByLibrary.simpleMessage("You"),
    "studentLiveSessionsError": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load live classes.",
    ),
    "studentLiveSpeakerOff": MessageLookupByLibrary.simpleMessage(
      "Mute speaker",
    ),
    "studentLiveSpeakerOn": MessageLookupByLibrary.simpleMessage(
      "Unmute speaker",
    ),
    "studentLiveTabChat": MessageLookupByLibrary.simpleMessage("Chat"),
    "studentLiveTabParticipants": MessageLookupByLibrary.simpleMessage(
      "Participants",
    ),
    "studentLiveTabWhiteboard": MessageLookupByLibrary.simpleMessage(
      "Whiteboard",
    ),
    "studentLiveUntitled": MessageLookupByLibrary.simpleMessage("Live session"),
    "studentLiveViewOnlyHint": MessageLookupByLibrary.simpleMessage(
      "You are watching and listening. Your mic and camera stay off.",
    ),
    "studentLiveWaitingTeacher": MessageLookupByLibrary.simpleMessage(
      "The teacher hasn\'t turned on the camera or shared the screen yet.",
    ),
    "studentLiveWhiteboardEmpty": MessageLookupByLibrary.simpleMessage(
      "The teacher hasn\'t drawn anything yet.",
    ),
    "studentLiveWhiteboardError": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load the whiteboard.",
    ),
    "studentLiveWhiteboardFit": MessageLookupByLibrary.simpleMessage(
      "Fit board to screen",
    ),
    "studentLiveWhiteboardFullscreen": MessageLookupByLibrary.simpleMessage(
      "Open whiteboard full screen",
    ),
    "studentLiveWhiteboardLocked": MessageLookupByLibrary.simpleMessage(
      "The teacher has locked the board",
    ),
    "studentLiveWhiteboardViewOnly": MessageLookupByLibrary.simpleMessage(
      "View only · Pinch to zoom",
    ),
    "studentMinutes": m414,
    "studentMonthApril": MessageLookupByLibrary.simpleMessage("April"),
    "studentMonthAugust": MessageLookupByLibrary.simpleMessage("August"),
    "studentMonthDecember": MessageLookupByLibrary.simpleMessage("December"),
    "studentMonthFebruary": MessageLookupByLibrary.simpleMessage("February"),
    "studentMonthJanuary": MessageLookupByLibrary.simpleMessage("January"),
    "studentMonthJuly": MessageLookupByLibrary.simpleMessage("July"),
    "studentMonthJune": MessageLookupByLibrary.simpleMessage("June"),
    "studentMonthMarch": MessageLookupByLibrary.simpleMessage("March"),
    "studentMonthMay": MessageLookupByLibrary.simpleMessage("May"),
    "studentMonthNovember": MessageLookupByLibrary.simpleMessage("November"),
    "studentMonthOctober": MessageLookupByLibrary.simpleMessage("October"),
    "studentMonthSeptember": MessageLookupByLibrary.simpleMessage("September"),
    "studentMsgActionFailed": MessageLookupByLibrary.simpleMessage(
      "Action failed.",
    ),
    "studentMsgAttach": MessageLookupByLibrary.simpleMessage("Attach"),
    "studentMsgAttachFile": MessageLookupByLibrary.simpleMessage("File"),
    "studentMsgAttachGone": MessageLookupByLibrary.simpleMessage(
      "The attachment is no longer available. Please choose it again.",
    ),
    "studentMsgAttachImage": MessageLookupByLibrary.simpleMessage("Photo"),
    "studentMsgAttachOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Could not open the file. Please try again.",
    ),
    "studentMsgAttachRemove": m415,
    "studentMsgAttachTooLarge": MessageLookupByLibrary.simpleMessage(
      "The file is larger than 4 MB.",
    ),
    "studentMsgAttachTooMany": MessageLookupByLibrary.simpleMessage(
      "You can send up to 10 files per message.",
    ),
    "studentMsgAttachTypeNotAllowed": MessageLookupByLibrary.simpleMessage(
      "Unsupported file type. You can send images, PDF, Word, Excel, PowerPoint, ZIP or TXT.",
    ),
    "studentMsgAttachUnavailable": MessageLookupByLibrary.simpleMessage(
      "Attachments are temporarily unavailable.",
    ),
    "studentMsgAttachUnreadable": MessageLookupByLibrary.simpleMessage(
      "Could not read the selected file.",
    ),
    "studentMsgAttachUploading": MessageLookupByLibrary.simpleMessage(
      "Uploading…",
    ),
    "studentMsgAttachUsed": MessageLookupByLibrary.simpleMessage(
      "This file was already sent. Please choose it again.",
    ),
    "studentMsgAttachment": MessageLookupByLibrary.simpleMessage(
      "Sent an attachment",
    ),
    "studentMsgBlocked": MessageLookupByLibrary.simpleMessage(
      "You can\'t send messages in this conversation.",
    ),
    "studentMsgCancelEdit": MessageLookupByLibrary.simpleMessage(
      "Cancel editing",
    ),
    "studentMsgComposerHint": MessageLookupByLibrary.simpleMessage(
      "Type a message…",
    ),
    "studentMsgCopied": MessageLookupByLibrary.simpleMessage("Copied"),
    "studentMsgCopy": MessageLookupByLibrary.simpleMessage("Copy"),
    "studentMsgDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "studentMsgDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "This message will be removed for everyone.",
    ),
    "studentMsgDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Delete message?",
    ),
    "studentMsgDiscard": MessageLookupByLibrary.simpleMessage("Remove"),
    "studentMsgEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "studentMsgEditTargetDeleted": MessageLookupByLibrary.simpleMessage(
      "The message you were editing was deleted.",
    ),
    "studentMsgEdited": MessageLookupByLibrary.simpleMessage("edited"),
    "studentMsgEditing": MessageLookupByLibrary.simpleMessage(
      "Editing message",
    ),
    "studentMsgEmpty": MessageLookupByLibrary.simpleMessage(
      "No conversations yet",
    ),
    "studentMsgGroup": MessageLookupByLibrary.simpleMessage("Group"),
    "studentMsgMembers": m416,
    "studentMsgMore": MessageLookupByLibrary.simpleMessage("More options"),
    "studentMsgMute": MessageLookupByLibrary.simpleMessage(
      "Mute notifications",
    ),
    "studentMsgMuted": MessageLookupByLibrary.simpleMessage("Muted"),
    "studentMsgNoMatch": MessageLookupByLibrary.simpleMessage(
      "No matching conversations",
    ),
    "studentMsgNoMessagesYet": MessageLookupByLibrary.simpleMessage(
      "No messages yet",
    ),
    "studentMsgNotAllowed": MessageLookupByLibrary.simpleMessage(
      "You can only message teachers of your courses, linked parents, friends or admins.",
    ),
    "studentMsgNotFound": MessageLookupByLibrary.simpleMessage(
      "Conversation not found or you are no longer a member.",
    ),
    "studentMsgOnline": MessageLookupByLibrary.simpleMessage("Online"),
    "studentMsgOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t open the conversation.",
    ),
    "studentMsgPin": MessageLookupByLibrary.simpleMessage("Pin"),
    "studentMsgPinned": MessageLookupByLibrary.simpleMessage("Pinned message"),
    "studentMsgPinnedConversation": MessageLookupByLibrary.simpleMessage(
      "Pinned",
    ),
    "studentMsgPreviewFallback": MessageLookupByLibrary.simpleMessage(
      "Open to view messages",
    ),
    "studentMsgPreviewFile": MessageLookupByLibrary.simpleMessage("[File]"),
    "studentMsgPreviewImage": MessageLookupByLibrary.simpleMessage("[Photo]"),
    "studentMsgRetry": MessageLookupByLibrary.simpleMessage("Send again"),
    "studentMsgSearchConversationsSection":
        MessageLookupByLibrary.simpleMessage("Conversations"),
    "studentMsgSearchHint": MessageLookupByLibrary.simpleMessage(
      "Search conversations and messages",
    ),
    "studentMsgSearchMessagesSection": MessageLookupByLibrary.simpleMessage(
      "Matching messages",
    ),
    "studentMsgSearchNoResult": MessageLookupByLibrary.simpleMessage(
      "No messages found",
    ),
    "studentMsgSend": MessageLookupByLibrary.simpleMessage("Send"),
    "studentMsgSendFailed": MessageLookupByLibrary.simpleMessage(
      "Not sent. Tap to retry",
    ),
    "studentMsgSending": MessageLookupByLibrary.simpleMessage("Sending…"),
    "studentMsgTitle": MessageLookupByLibrary.simpleMessage("Messages"),
    "studentMsgToday": MessageLookupByLibrary.simpleMessage("Today"),
    "studentMsgTooLong": MessageLookupByLibrary.simpleMessage(
      "Message is too long",
    ),
    "studentMsgTypingMany": MessageLookupByLibrary.simpleMessage(
      "Several people are typing…",
    ),
    "studentMsgTypingOne": m417,
    "studentMsgTypingSomeone": MessageLookupByLibrary.simpleMessage(
      "Someone is typing…",
    ),
    "studentMsgUnknownUser": MessageLookupByLibrary.simpleMessage("User"),
    "studentMsgUnmute": MessageLookupByLibrary.simpleMessage(
      "Unmute notifications",
    ),
    "studentMsgUnpin": MessageLookupByLibrary.simpleMessage("Unpin"),
    "studentMsgUnreadBadge": m418,
    "studentMsgYesterday": MessageLookupByLibrary.simpleMessage("Yesterday"),
    "studentMsgYou": m419,
    "studentMyReportsEmpty": MessageLookupByLibrary.simpleMessage(
      "You haven\'t sent any reports",
    ),
    "studentMyReportsLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load reports",
    ),
    "studentMyReportsTitle": MessageLookupByLibrary.simpleMessage("My reports"),
    "studentNavAccount": MessageLookupByLibrary.simpleMessage("Account"),
    "studentNavAchievements": MessageLookupByLibrary.simpleMessage(
      "Achievements",
    ),
    "studentNavHome": MessageLookupByLibrary.simpleMessage("Home"),
    "studentNavLearning": MessageLookupByLibrary.simpleMessage("Learning"),
    "studentNavSchedule": MessageLookupByLibrary.simpleMessage("Schedule"),
    "studentNotesAtTimestamp": m420,
    "studentNotesCharCount": m421,
    "studentNotesComposerHint": MessageLookupByLibrary.simpleMessage(
      "Write down what you just learned...",
    ),
    "studentNotesCopied": MessageLookupByLibrary.simpleMessage(
      "Note copied to clipboard",
    ),
    "studentNotesCopyTooltip": MessageLookupByLibrary.simpleMessage(
      "Copy note",
    ),
    "studentNotesCreated": MessageLookupByLibrary.simpleMessage("Note saved"),
    "studentNotesDaysAgo": m422,
    "studentNotesDeleteButton": MessageLookupByLibrary.simpleMessage("Delete"),
    "studentNotesDeleteConfirmMessage": MessageLookupByLibrary.simpleMessage(
      "This note will be permanently deleted.",
    ),
    "studentNotesDeleteConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Delete this note?",
    ),
    "studentNotesDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t delete the note.",
    ),
    "studentNotesDeleteTooltip": MessageLookupByLibrary.simpleMessage(
      "Delete note",
    ),
    "studentNotesDeleted": MessageLookupByLibrary.simpleMessage("Note deleted"),
    "studentNotesEditTooltip": MessageLookupByLibrary.simpleMessage(
      "Edit note",
    ),
    "studentNotesEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Take notes to remember what you have learned!",
    ),
    "studentNotesEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No notes yet",
    ),
    "studentNotesForbidden": MessageLookupByLibrary.simpleMessage(
      "Enroll in this course to use notes.",
    ),
    "studentNotesHeader": m423,
    "studentNotesHoursAgo": m424,
    "studentNotesJustNow": MessageLookupByLibrary.simpleMessage("Just now"),
    "studentNotesLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load your notes.",
    ),
    "studentNotesMinutesAgo": m425,
    "studentNotesSaveButton": MessageLookupByLibrary.simpleMessage("Save note"),
    "studentNotesSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t save the note. Your text has been kept.",
    ),
    "studentNotesSaving": MessageLookupByLibrary.simpleMessage("Saving..."),
    "studentNotesSyncedBadge": MessageLookupByLibrary.simpleMessage(
      "Synced with web",
    ),
    "studentNotesTooLong": m426,
    "studentNotesUpdated": MessageLookupByLibrary.simpleMessage("Note updated"),
    "studentNotesVideoDemoBadge": MessageLookupByLibrary.simpleMessage(
      "SAMPLE VIDEO (DEMO)",
    ),
    "studentNotifDaysAgo": m427,
    "studentNotifEarlier": MessageLookupByLibrary.simpleMessage("Earlier"),
    "studentNotifEmptySubtitle": MessageLookupByLibrary.simpleMessage(
      "You\'ll be notified when there are new updates on courses, assignments or events.",
    ),
    "studentNotifEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No notifications",
    ),
    "studentNotifHoursAgo": m428,
    "studentNotifLoadError": MessageLookupByLibrary.simpleMessage(
      "Unable to load notifications",
    ),
    "studentNotifMarkAllRead": MessageLookupByLibrary.simpleMessage(
      "Mark all read",
    ),
    "studentNotifMinutesAgo": m429,
    "studentOrderCancelDone": MessageLookupByLibrary.simpleMessage(
      "Order cancelled",
    ),
    "studentOrderCancelledEvent": MessageLookupByLibrary.simpleMessage(
      "Order cancelled",
    ),
    "studentOrderCodeLabel": MessageLookupByLibrary.simpleMessage("Order code"),
    "studentOrderContinuePay": MessageLookupByLibrary.simpleMessage(
      "Continue payment",
    ),
    "studentOrderCopyCode": MessageLookupByLibrary.simpleMessage(
      "Copy order code",
    ),
    "studentOrderCourses": MessageLookupByLibrary.simpleMessage("Courses"),
    "studentOrderCreated": MessageLookupByLibrary.simpleMessage("Order placed"),
    "studentOrderDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Order details",
    ),
    "studentOrderDiscount": MessageLookupByLibrary.simpleMessage("Discount"),
    "studentOrderFee": MessageLookupByLibrary.simpleMessage("Fee"),
    "studentOrderMethod": MessageLookupByLibrary.simpleMessage("Method"),
    "studentOrderMethodBank": MessageLookupByLibrary.simpleMessage(
      "Bank transfer",
    ),
    "studentOrderMethodQr": MessageLookupByLibrary.simpleMessage("VietQR"),
    "studentOrderNotFound": MessageLookupByLibrary.simpleMessage(
      "Order not found",
    ),
    "studentOrderPaid": MessageLookupByLibrary.simpleMessage(
      "Payment received",
    ),
    "studentOrderParentNote": MessageLookupByLibrary.simpleMessage(
      "Created by your parent",
    ),
    "studentOrderPayBy": MessageLookupByLibrary.simpleMessage("Pay by"),
    "studentOrderPayment": MessageLookupByLibrary.simpleMessage("Payment"),
    "studentOrderRefundNeeded": MessageLookupByLibrary.simpleMessage(
      "Payment arrived late. Support will refund you.",
    ),
    "studentOrderSelfStudy": MessageLookupByLibrary.simpleMessage("Self-paced"),
    "studentOrderStatusExpired": MessageLookupByLibrary.simpleMessage(
      "Expired",
    ),
    "studentOrderStatusFailed": MessageLookupByLibrary.simpleMessage("Failed"),
    "studentOrderSubtotal": MessageLookupByLibrary.simpleMessage("Subtotal"),
    "studentOrderTimeline": MessageLookupByLibrary.simpleMessage("Timeline"),
    "studentOrdersAll": MessageLookupByLibrary.simpleMessage("All"),
    "studentOrdersAwaiting": MessageLookupByLibrary.simpleMessage(
      "Awaiting payment",
    ),
    "studentOrdersCancelled": MessageLookupByLibrary.simpleMessage("Cancelled"),
    "studentOrdersCompleted": MessageLookupByLibrary.simpleMessage("Completed"),
    "studentOrdersEmptyText": MessageLookupByLibrary.simpleMessage(
      "Your course orders will show up here.",
    ),
    "studentOrdersEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No orders yet",
    ),
    "studentOrdersHint": MessageLookupByLibrary.simpleMessage(
      "Course orders and payment status",
    ),
    "studentOrdersItemsMore": m430,
    "studentOrdersLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load orders",
    ),
    "studentOrdersRefunded": MessageLookupByLibrary.simpleMessage("Refunded"),
    "studentOrdersTitle": MessageLookupByLibrary.simpleMessage("My orders"),
    "studentPayAccountName": MessageLookupByLibrary.simpleMessage("Holder"),
    "studentPayBank": MessageLookupByLibrary.simpleMessage("Bank"),
    "studentPayCancelOrder": MessageLookupByLibrary.simpleMessage(
      "Cancel order",
    ),
    "studentPayCancelText": MessageLookupByLibrary.simpleMessage(
      "If you already paid, don\'t cancel. Tap \"I\'ve transferred\" instead.",
    ),
    "studentPayCancelTitle": m431,
    "studentPayCoinLabel": m432,
    "studentPayKeepOrder": MessageLookupByLibrary.simpleMessage("Keep order"),
    "studentPayManualNote": MessageLookupByLibrary.simpleMessage(
      "Use the exact transfer note so the system can match it.",
    ),
    "studentPayMore": MessageLookupByLibrary.simpleMessage("More options"),
    "studentPayNotForSale": MessageLookupByLibrary.simpleMessage(
      "This course is no longer for sale.",
    ),
    "studentPayOrderCourses": m433,
    "studentPayOrderLabel": m434,
    "studentPayParentOrder": MessageLookupByLibrary.simpleMessage(
      "Your parent created this order, so only they can cancel it.",
    ),
    "studentPayRecheckIn": m435,
    "studentPayResultCancelledText": MessageLookupByLibrary.simpleMessage(
      "You can order the course again any time.",
    ),
    "studentPayResultCancelledTitle": MessageLookupByLibrary.simpleMessage(
      "Order cancelled",
    ),
    "studentPayResultCoinsText": m436,
    "studentPayResultExpiredText": MessageLookupByLibrary.simpleMessage(
      "If you already paid, don\'t pay again. Open the order to check.",
    ),
    "studentPayResultFailedText": MessageLookupByLibrary.simpleMessage(
      "If you already paid, contact support with the order code.",
    ),
    "studentPayResultFailedTitle": MessageLookupByLibrary.simpleMessage(
      "Payment not completed",
    ),
    "studentPayResultHome": MessageLookupByLibrary.simpleMessage(
      "Back to home",
    ),
    "studentPayResultLateText": MessageLookupByLibrary.simpleMessage(
      "Your payment arrived late. Support will refund you.",
    ),
    "studentPayResultNewCode": MessageLookupByLibrary.simpleMessage("New code"),
    "studentPayResultProcessingText": MessageLookupByLibrary.simpleMessage(
      "This usually takes a few minutes. You\'ll be notified when it\'s done.",
    ),
    "studentPayResultProcessingTitle": MessageLookupByLibrary.simpleMessage(
      "Confirming payment",
    ),
    "studentPayResultStartLearning": MessageLookupByLibrary.simpleMessage(
      "Start learning",
    ),
    "studentPayResultSuccessTitle": MessageLookupByLibrary.simpleMessage(
      "Payment successful",
    ),
    "studentPayResultUnlocked": MessageLookupByLibrary.simpleMessage(
      "Unlocked",
    ),
    "studentPayResultViewOrder": MessageLookupByLibrary.simpleMessage(
      "View order",
    ),
    "studentPaySaveQr": MessageLookupByLibrary.simpleMessage("Save QR code"),
    "studentPaySaveQrFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t save the QR code",
    ),
    "studentPayVerifying": MessageLookupByLibrary.simpleMessage(
      "This order is being reconciled. Try again later.",
    ),
    "studentPayVoucherFirstOrder": MessageLookupByLibrary.simpleMessage(
      "This voucher only works on your first order.",
    ),
    "studentPortfolioAccountCategory": MessageLookupByLibrary.simpleMessage(
      "STUDENT ACCOUNT",
    ),
    "studentPortfolioAdd": MessageLookupByLibrary.simpleMessage("Add"),
    "studentPortfolioAddExperience": MessageLookupByLibrary.simpleMessage(
      "Add experience",
    ),
    "studentPortfolioAddProject": MessageLookupByLibrary.simpleMessage(
      "Add project",
    ),
    "studentPortfolioAddSkill": MessageLookupByLibrary.simpleMessage(
      "Add skill",
    ),
    "studentPortfolioAssistantApply": MessageLookupByLibrary.simpleMessage(
      "Apply to draft",
    ),
    "studentPortfolioAssistantFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t send, try again",
    ),
    "studentPortfolioAssistantInputHint": MessageLookupByLibrary.simpleMessage(
      "Ask the assistant…",
    ),
    "studentPortfolioAssistantIntroText": MessageLookupByLibrary.simpleMessage(
      "Ask for help with your intro, projects and skills.",
    ),
    "studentPortfolioAssistantIntroTitle": MessageLookupByLibrary.simpleMessage(
      "Portfolio writing assistant",
    ),
    "studentPortfolioAssistantLimited": MessageLookupByLibrary.simpleMessage(
      "Out of requests",
    ),
    "studentPortfolioAssistantLimitedUntil": m437,
    "studentPortfolioAssistantOpen": MessageLookupByLibrary.simpleMessage(
      "AI assistant",
    ),
    "studentPortfolioAssistantPromptIntro":
        MessageLookupByLibrary.simpleMessage("Write my intro"),
    "studentPortfolioAssistantPromptProjects":
        MessageLookupByLibrary.simpleMessage("Describe my projects"),
    "studentPortfolioAssistantPromptSkills":
        MessageLookupByLibrary.simpleMessage("Suggest skills"),
    "studentPortfolioAssistantQuota": m438,
    "studentPortfolioAssistantResetAt": m439,
    "studentPortfolioAssistantSend": MessageLookupByLibrary.simpleMessage(
      "Send",
    ),
    "studentPortfolioAssistantSuggestion": MessageLookupByLibrary.simpleMessage(
      "Suggested portfolio",
    ),
    "studentPortfolioAssistantTitle": MessageLookupByLibrary.simpleMessage(
      "Portfolio assistant",
    ),
    "studentPortfolioAssistantUnavailable":
        MessageLookupByLibrary.simpleMessage(
          "AI assistant is unavailable right now",
        ),
    "studentPortfolioCreate": MessageLookupByLibrary.simpleMessage(
      "Create portfolio",
    ),
    "studentPortfolioDemo": MessageLookupByLibrary.simpleMessage(
      "DEMO — Sample portfolio data",
    ),
    "studentPortfolioDiscard": MessageLookupByLibrary.simpleMessage("Discard"),
    "studentPortfolioDiscardMessage": MessageLookupByLibrary.simpleMessage(
      "Unsaved changes will be lost.",
    ),
    "studentPortfolioDiscardTitle": MessageLookupByLibrary.simpleMessage(
      "Discard changes?",
    ),
    "studentPortfolioEdit": MessageLookupByLibrary.simpleMessage(
      "Edit portfolio",
    ),
    "studentPortfolioEditExperience": MessageLookupByLibrary.simpleMessage(
      "Edit experience",
    ),
    "studentPortfolioEditProject": MessageLookupByLibrary.simpleMessage(
      "Edit project",
    ),
    "studentPortfolioEmptyExperience": MessageLookupByLibrary.simpleMessage(
      "No experience yet",
    ),
    "studentPortfolioEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Build one from your courses and coding work.",
    ),
    "studentPortfolioEmptyProjects": MessageLookupByLibrary.simpleMessage(
      "No projects yet",
    ),
    "studentPortfolioEmptySkills": MessageLookupByLibrary.simpleMessage(
      "No skills yet",
    ),
    "studentPortfolioEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No portfolio yet",
    ),
    "studentPortfolioExperienceDetail": MessageLookupByLibrary.simpleMessage(
      "Details",
    ),
    "studentPortfolioExperienceTitle": MessageLookupByLibrary.simpleMessage(
      "Title",
    ),
    "studentPortfolioFieldEmail": MessageLookupByLibrary.simpleMessage(
      "Contact email",
    ),
    "studentPortfolioFieldFullName": MessageLookupByLibrary.simpleMessage(
      "Full name",
    ),
    "studentPortfolioFieldHeadline": MessageLookupByLibrary.simpleMessage(
      "Headline",
    ),
    "studentPortfolioFieldLinks": MessageLookupByLibrary.simpleMessage(
      "Links (one per line)",
    ),
    "studentPortfolioFieldRequired": MessageLookupByLibrary.simpleMessage(
      "Required",
    ),
    "studentPortfolioFieldSummary": MessageLookupByLibrary.simpleMessage(
      "About you",
    ),
    "studentPortfolioFieldTooLong": m440,
    "studentPortfolioFixErrors": MessageLookupByLibrary.simpleMessage(
      "Fill in headline, about and full name",
    ),
    "studentPortfolioHideSection": m441,
    "studentPortfolioItemDelete": MessageLookupByLibrary.simpleMessage(
      "Delete",
    ),
    "studentPortfolioItemEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "studentPortfolioKeepEditing": MessageLookupByLibrary.simpleMessage(
      "Keep editing",
    ),
    "studentPortfolioLimitReached": m442,
    "studentPortfolioLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load portfolio",
    ),
    "studentPortfolioOptional": MessageLookupByLibrary.simpleMessage(
      "Optional",
    ),
    "studentPortfolioProfileTitle": MessageLookupByLibrary.simpleMessage(
      "Personal information",
    ),
    "studentPortfolioProjectHighlights": MessageLookupByLibrary.simpleMessage(
      "Highlights (one per line)",
    ),
    "studentPortfolioProjectRole": MessageLookupByLibrary.simpleMessage("Role"),
    "studentPortfolioProjectTech": MessageLookupByLibrary.simpleMessage(
      "Tech stack (comma separated)",
    ),
    "studentPortfolioProjectTitle": MessageLookupByLibrary.simpleMessage(
      "Project name",
    ),
    "studentPortfolioRemoveItem": m443,
    "studentPortfolioSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t save portfolio",
    ),
    "studentPortfolioSaved": MessageLookupByLibrary.simpleMessage(
      "Portfolio saved",
    ),
    "studentPortfolioSectionCertificates": MessageLookupByLibrary.simpleMessage(
      "Certificates",
    ),
    "studentPortfolioSectionContact": MessageLookupByLibrary.simpleMessage(
      "Contact",
    ),
    "studentPortfolioSectionCourses": MessageLookupByLibrary.simpleMessage(
      "Courses",
    ),
    "studentPortfolioSectionExperience": MessageLookupByLibrary.simpleMessage(
      "Experience",
    ),
    "studentPortfolioSectionProjects": MessageLookupByLibrary.simpleMessage(
      "Projects",
    ),
    "studentPortfolioSectionSkills": MessageLookupByLibrary.simpleMessage(
      "Skills",
    ),
    "studentPortfolioSectionSummary": MessageLookupByLibrary.simpleMessage(
      "About",
    ),
    "studentPortfolioShowSection": m444,
    "studentPortfolioSkillHint": MessageLookupByLibrary.simpleMessage(
      "e.g. SQL",
    ),
    "studentPortfolioSkillsDefaultGroup": MessageLookupByLibrary.simpleMessage(
      "Skills",
    ),
    "studentPortfolioTabInfo": MessageLookupByLibrary.simpleMessage("Info"),
    "studentPortfolioUnavailable": MessageLookupByLibrary.simpleMessage(
      "Portfolio is not available yet",
    ),
    "studentPortfolioUpdatedAt": m445,
    "studentPublicProfileAchievements": MessageLookupByLibrary.simpleMessage(
      "Featured achievements",
    ),
    "studentPublicProfileActivity": MessageLookupByLibrary.simpleMessage(
      "Learning activity",
    ),
    "studentPublicProfileActivityCount": m446,
    "studentPublicProfileCourseCount": MessageLookupByLibrary.simpleMessage(
      "Courses completed",
    ),
    "studentPublicProfileCourses": MessageLookupByLibrary.simpleMessage(
      "Completed courses",
    ),
    "studentPublicProfileDailyActivity": MessageLookupByLibrary.simpleMessage(
      "Daily activity",
    ),
    "studentPublicProfileEmpty": MessageLookupByLibrary.simpleMessage(
      "No data yet.",
    ),
    "studentPublicProfileJoined": m447,
    "studentPublicProfileLevel": MessageLookupByLibrary.simpleMessage("Level"),
    "studentPublicProfileLevelNext": m448,
    "studentPublicProfileLevelValue": m449,
    "studentPublicProfileNotFound": MessageLookupByLibrary.simpleMessage(
      "Profile not found.",
    ),
    "studentPublicProfilePoints": MessageLookupByLibrary.simpleMessage(
      "Points",
    ),
    "studentPublicProfilePrivate": MessageLookupByLibrary.simpleMessage(
      "This profile is private.",
    ),
    "studentPublicProfileStatCourses": m450,
    "studentPublicProfileStatLevel": m451,
    "studentPublicProfileStatPoints": m452,
    "studentPublicProfileStatStreak": m453,
    "studentPublicProfileStreak": MessageLookupByLibrary.simpleMessage(
      "Daily streak",
    ),
    "studentPublicProfileTabAchievements": MessageLookupByLibrary.simpleMessage(
      "Achievements",
    ),
    "studentPublicProfileTabActivity": MessageLookupByLibrary.simpleMessage(
      "Activity",
    ),
    "studentPublicProfileTabCourses": MessageLookupByLibrary.simpleMessage(
      "Courses",
    ),
    "studentPublicProfileTitle": MessageLookupByLibrary.simpleMessage(
      "Public profile",
    ),
    "studentPublicProfileToday": MessageLookupByLibrary.simpleMessage("Today"),
    "studentPublicProfileWeeklyMinutes": MessageLookupByLibrary.simpleMessage(
      "Study minutes, last 7 days",
    ),
    "studentPublicProfileWeeklyMinutesBar": m454,
    "studentPublicProfileWeeklyMinutesTotal": m455,
    "studentQuizAttemptLimitNote": MessageLookupByLibrary.simpleMessage(
      "Each quiz is limited to 5 attempts",
    ),
    "studentQuizAttemptsLeft": m456,
    "studentQuizAttemptsUnlimited": MessageLookupByLibrary.simpleMessage(
      "Unlimited attempts",
    ),
    "studentQuizBenchmarkAbove": m457,
    "studentQuizBenchmarkBelow": m458,
    "studentQuizBenchmarkLabel": m459,
    "studentQuizCannotLoad": MessageLookupByLibrary.simpleMessage(
      "Unable to load quiz",
    ),
    "studentQuizConfirmFlagged": m460,
    "studentQuizConfirmSubmitTitle": MessageLookupByLibrary.simpleMessage(
      "Submit quiz?",
    ),
    "studentQuizConfirmUnanswered": m461,
    "studentQuizConfirmUnansweredFlagged": m462,
    "studentQuizContinue": MessageLookupByLibrary.simpleMessage("Continue"),
    "studentQuizDifficultyAdvanced": MessageLookupByLibrary.simpleMessage(
      "Advanced",
    ),
    "studentQuizDifficultyEasy": MessageLookupByLibrary.simpleMessage("Easy"),
    "studentQuizDifficultyMedium": MessageLookupByLibrary.simpleMessage(
      "Medium",
    ),
    "studentQuizFeedbackAlmostDesc": MessageLookupByLibrary.simpleMessage(
      "You\'re just short of 70%. Review the wrong answers and try again.",
    ),
    "studentQuizFeedbackAlmostTitle": MessageLookupByLibrary.simpleMessage(
      "Just a little more effort!",
    ),
    "studentQuizFeedbackExcellentDesc": MessageLookupByLibrary.simpleMessage(
      "You show outstanding academic thinking and are ready for the next lesson.",
    ),
    "studentQuizFeedbackExcellentTitle": MessageLookupByLibrary.simpleMessage(
      "Excellent! Very solid knowledge",
    ),
    "studentQuizFeedbackFailedDesc": MessageLookupByLibrary.simpleMessage(
      "Take a few minutes to review the lecture before retaking.",
    ),
    "studentQuizFeedbackFailedTitle": MessageLookupByLibrary.simpleMessage(
      "Below the academic requirement",
    ),
    "studentQuizFeedbackPassedDesc": MessageLookupByLibrary.simpleMessage(
      "You\'ve met the academic standard for this lesson\'s fundamentals.",
    ),
    "studentQuizFeedbackPassedTitle": MessageLookupByLibrary.simpleMessage(
      "Congratulations, you passed! 👏",
    ),
    "studentQuizFeedbackPerfectDesc": MessageLookupByLibrary.simpleMessage(
      "You\'ve fully mastered all the in-depth knowledge of this module.",
    ),
    "studentQuizFeedbackPerfectTitle": MessageLookupByLibrary.simpleMessage(
      "A perfect 100%! Flawless mastery",
    ),
    "studentQuizFilterCorrect": MessageLookupByLibrary.simpleMessage("Correct"),
    "studentQuizFilterTotal": MessageLookupByLibrary.simpleMessage("Total"),
    "studentQuizFilterWrong": MessageLookupByLibrary.simpleMessage("Wrong"),
    "studentQuizFlagged": MessageLookupByLibrary.simpleMessage("Flagged"),
    "studentQuizForbidden": MessageLookupByLibrary.simpleMessage(
      "You are not enrolled or this quiz is locked.",
    ),
    "studentQuizHeaderProgress": m463,
    "studentQuizHistoryAccountHint": MessageLookupByLibrary.simpleMessage(
      "Scores and results of your quiz attempts",
    ),
    "studentQuizHistoryEmptyBody": MessageLookupByLibrary.simpleMessage(
      "Quizzes in your lessons will show up here after you take them.",
    ),
    "studentQuizHistoryEmptyFiltered": MessageLookupByLibrary.simpleMessage(
      "No attempts match this filter yet.",
    ),
    "studentQuizHistoryEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No quizzes yet",
    ),
    "studentQuizHistoryErrorBody": MessageLookupByLibrary.simpleMessage(
      "Check your connection and try again.",
    ),
    "studentQuizHistoryErrorTitle": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load your history",
    ),
    "studentQuizHistoryFailed": MessageLookupByLibrary.simpleMessage(
      "Not passed",
    ),
    "studentQuizHistoryFilterAll": MessageLookupByLibrary.simpleMessage("All"),
    "studentQuizHistoryFilterOfficial": MessageLookupByLibrary.simpleMessage(
      "Official",
    ),
    "studentQuizHistoryFilterPractice": MessageLookupByLibrary.simpleMessage(
      "Practice",
    ),
    "studentQuizHistoryInProgress": MessageLookupByLibrary.simpleMessage(
      "In progress",
    ),
    "studentQuizHistoryLoadMore": MessageLookupByLibrary.simpleMessage(
      "Load more",
    ),
    "studentQuizHistoryLoadMoreFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load more. Tap to retry",
    ),
    "studentQuizHistoryMinutes": m464,
    "studentQuizHistoryPassed": MessageLookupByLibrary.simpleMessage("Passed"),
    "studentQuizHistoryRetry": MessageLookupByLibrary.simpleMessage(
      "Try again",
    ),
    "studentQuizHistorySeconds": m465,
    "studentQuizHistoryStandalone": MessageLookupByLibrary.simpleMessage(
      "Standalone quiz",
    ),
    "studentQuizHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "Quiz history",
    ),
    "studentQuizHistoryToday": m466,
    "studentQuizKeepWorking": MessageLookupByLibrary.simpleMessage(
      "Keep working",
    ),
    "studentQuizLegendAnswered": MessageLookupByLibrary.simpleMessage(
      "Answered",
    ),
    "studentQuizLegendCurrent": MessageLookupByLibrary.simpleMessage("Current"),
    "studentQuizLegendFlagged": m467,
    "studentQuizLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load the quiz. Please try again.",
    ),
    "studentQuizLockedByContest": MessageLookupByLibrary.simpleMessage(
      "This quiz is being used in a contest. Please take it from the Contests section.",
    ),
    "studentQuizMarkReview": MessageLookupByLibrary.simpleMessage("Review"),
    "studentQuizMaxAttempts": MessageLookupByLibrary.simpleMessage(
      "You have used all attempts for this quiz",
    ),
    "studentQuizMetricAccuracy": MessageLookupByLibrary.simpleMessage(
      "ACCURACY",
    ),
    "studentQuizMetricCorrectPercent": m468,
    "studentQuizMetricReward": MessageLookupByLibrary.simpleMessage("REWARD"),
    "studentQuizMetricSpeed": MessageLookupByLibrary.simpleMessage("SPEED"),
    "studentQuizMetricStreak": m469,
    "studentQuizMetricTime": MessageLookupByLibrary.simpleMessage("TIME"),
    "studentQuizMetricTimeLimit": m470,
    "studentQuizModeContest": MessageLookupByLibrary.simpleMessage("Contest"),
    "studentQuizModeOfficial": MessageLookupByLibrary.simpleMessage("Official"),
    "studentQuizModeOther": MessageLookupByLibrary.simpleMessage("Other"),
    "studentQuizModePractice": MessageLookupByLibrary.simpleMessage("Practice"),
    "studentQuizMultiSelectBadge": MessageLookupByLibrary.simpleMessage(
      "Multiple answers",
    ),
    "studentQuizMultiSelectHint": MessageLookupByLibrary.simpleMessage(
      "You can choose more than one correct answer",
    ),
    "studentQuizMultiSelectNote": MessageLookupByLibrary.simpleMessage(
      "• Question with more than one correct answer",
    ),
    "studentQuizMultiSelectTag": MessageLookupByLibrary.simpleMessage(
      "Multi-select",
    ),
    "studentQuizNextLocked": MessageLookupByLibrary.simpleMessage(
      "NEXT LESSON LOCKED (NEED ≥ 70%)",
    ),
    "studentQuizNextLockedDesc": m471,
    "studentQuizNextUnlocked": MessageLookupByLibrary.simpleMessage(
      "NEXT LESSON UNLOCKED",
    ),
    "studentQuizNextUnlockedDesc": MessageLookupByLibrary.simpleMessage(
      "Ready to move on to the next lesson in your path",
    ),
    "studentQuizNoQuestions": MessageLookupByLibrary.simpleMessage(
      "This quiz has no questions",
    ),
    "studentQuizNotAttempted": MessageLookupByLibrary.simpleMessage(
      "Not attempted",
    ),
    "studentQuizNotFound": MessageLookupByLibrary.simpleMessage(
      "Quiz not found.",
    ),
    "studentQuizOutOfAttempts": MessageLookupByLibrary.simpleMessage(
      "Out of attempts",
    ),
    "studentQuizPaceCareful": MessageLookupByLibrary.simpleMessage("Careful"),
    "studentQuizPaceDefault": MessageLookupByLibrary.simpleMessage(
      "~20s/question",
    ),
    "studentQuizPaceFast": MessageLookupByLibrary.simpleMessage("Fast pace"),
    "studentQuizPaceOk": MessageLookupByLibrary.simpleMessage("Steady pace"),
    "studentQuizPacePerQuestion": m472,
    "studentQuizPaceStandard": MessageLookupByLibrary.simpleMessage(
      "Standard pace",
    ),
    "studentQuizPaletteButton": MessageLookupByLibrary.simpleMessage("Grid"),
    "studentQuizPaletteTitle": m473,
    "studentQuizPassRate": m474,
    "studentQuizProgressLabel": m475,
    "studentQuizQuestionCount": m476,
    "studentQuizQuestionIndex": m477,
    "studentQuizQuestionOf": m478,
    "studentQuizQuestionPalette": MessageLookupByLibrary.simpleMessage(
      "Question palette",
    ),
    "studentQuizResultAnalysisLabel": MessageLookupByLibrary.simpleMessage(
      "DETAILED ATTEMPT ANALYSIS",
    ),
    "studentQuizResultBackToLesson": MessageLookupByLibrary.simpleMessage(
      "Back to lesson",
    ),
    "studentQuizResultEmptyAll": MessageLookupByLibrary.simpleMessage(
      "No questions in the list",
    ),
    "studentQuizResultEmptyCorrect": MessageLookupByLibrary.simpleMessage(
      "No correct answers",
    ),
    "studentQuizResultEmptyWrong": MessageLookupByLibrary.simpleMessage(
      "Great! You didn\'t get any question wrong 🎉",
    ),
    "studentQuizResultRetake": MessageLookupByLibrary.simpleMessage(
      "Retake quiz",
    ),
    "studentQuizResultReviewError": MessageLookupByLibrary.simpleMessage(
      "An error occurred while loading the attempt",
    ),
    "studentQuizResultReviewLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Unable to load attempt details",
    ),
    "studentQuizResultShareSnack": MessageLookupByLibrary.simpleMessage(
      "Academic transcript snapshot created for sharing!",
    ),
    "studentQuizResultShareTooltip": MessageLookupByLibrary.simpleMessage(
      "Share achievement",
    ),
    "studentQuizResultTitle": MessageLookupByLibrary.simpleMessage(
      "Quiz result",
    ),
    "studentQuizReviewCorrect": MessageLookupByLibrary.simpleMessage("Correct"),
    "studentQuizReviewCorrectAnswer": MessageLookupByLibrary.simpleMessage(
      "Correct answer",
    ),
    "studentQuizReviewCorrectNotChosen": MessageLookupByLibrary.simpleMessage(
      "Correct answer (Not chosen)",
    ),
    "studentQuizReviewExplanation": MessageLookupByLibrary.simpleMessage(
      "Explanation",
    ),
    "studentQuizReviewIncorrect": MessageLookupByLibrary.simpleMessage(
      "Incorrect",
    ),
    "studentQuizReviewYouChose": MessageLookupByLibrary.simpleMessage(
      "(Your choice)",
    ),
    "studentQuizReviewYouChoseCorrect": MessageLookupByLibrary.simpleMessage(
      "You chose correctly",
    ),
    "studentQuizScore": m479,
    "studentQuizScoreLabel": MessageLookupByLibrary.simpleMessage("Score"),
    "studentQuizScoreUnsynced": m480,
    "studentQuizSkip": MessageLookupByLibrary.simpleMessage("Skip"),
    "studentQuizStampMastery": MessageLookupByLibrary.simpleMessage(
      "★ CERTIFIED EXCELLENT ★",
    ),
    "studentQuizStampNeedsWork": MessageLookupByLibrary.simpleMessage(
      "⚑ NEEDS MORE STUDY",
    ),
    "studentQuizStampPassed": MessageLookupByLibrary.simpleMessage(
      "✓ MEETS THE STANDARD",
    ),
    "studentQuizStatusFailed": MessageLookupByLibrary.simpleMessage(
      "Not passed",
    ),
    "studentQuizStatusNotSynced": MessageLookupByLibrary.simpleMessage(
      "Not synced",
    ),
    "studentQuizStatusPassed": MessageLookupByLibrary.simpleMessage("Passed"),
    "studentQuizStatusPractice": MessageLookupByLibrary.simpleMessage(
      "Practice",
    ),
    "studentQuizSubmitFailed": MessageLookupByLibrary.simpleMessage(
      "Could not submit the quiz. Please try again.",
    ),
    "studentQuizSubmitForbidden": MessageLookupByLibrary.simpleMessage(
      "Could not submit: you are not enrolled or this quiz has been locked.",
    ),
    "studentQuizSubmitNotFound": MessageLookupByLibrary.simpleMessage(
      "This attempt could not be found, so it was not submitted. Please take the quiz again.",
    ),
    "studentQuizSubmitNow": MessageLookupByLibrary.simpleMessage("Submit now"),
    "studentQuizSubmitQuizNow": MessageLookupByLibrary.simpleMessage(
      "Submit quiz now",
    ),
    "studentQuizSubmitWithUnanswered": m481,
    "studentQuizSyncWarning": MessageLookupByLibrary.simpleMessage(
      "Could not load results from the server. Scores shown (if any) are saved on this device and do not count toward completion.",
    ),
    "studentReportAction": MessageLookupByLibrary.simpleMessage("Report"),
    "studentReportAdminReply": MessageLookupByLibrary.simpleMessage(
      "Moderator response",
    ),
    "studentReportDescriptionHint": MessageLookupByLibrary.simpleMessage(
      "Optional",
    ),
    "studentReportDescriptionLabel": MessageLookupByLibrary.simpleMessage(
      "More details",
    ),
    "studentReportDescriptionShort": MessageLookupByLibrary.simpleMessage(
      "Description",
    ),
    "studentReportDetailTitle": MessageLookupByLibrary.simpleMessage("Report"),
    "studentReportDuplicate": MessageLookupByLibrary.simpleMessage(
      "You\'ve already reported this. Track it in Settings → My reports.",
    ),
    "studentReportFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t send the report",
    ),
    "studentReportHandledOn": m482,
    "studentReportReasonCopyright": MessageLookupByLibrary.simpleMessage(
      "Copyright violation",
    ),
    "studentReportReasonHarassment": MessageLookupByLibrary.simpleMessage(
      "Harassment or abuse",
    ),
    "studentReportReasonInappropriate": MessageLookupByLibrary.simpleMessage(
      "Inappropriate content",
    ),
    "studentReportReasonLabel": MessageLookupByLibrary.simpleMessage("Reason"),
    "studentReportReasonOther": MessageLookupByLibrary.simpleMessage(
      "Other reason",
    ),
    "studentReportReasonSpam": MessageLookupByLibrary.simpleMessage(
      "Spam or advertising",
    ),
    "studentReportSent": MessageLookupByLibrary.simpleMessage("Report sent"),
    "studentReportSentOn": m483,
    "studentReportStatusDismissed": MessageLookupByLibrary.simpleMessage(
      "Dismissed",
    ),
    "studentReportStatusPending": MessageLookupByLibrary.simpleMessage(
      "Pending",
    ),
    "studentReportStatusResolved": MessageLookupByLibrary.simpleMessage(
      "Resolved",
    ),
    "studentReportStatusReviewing": MessageLookupByLibrary.simpleMessage(
      "In review",
    ),
    "studentReportStatusUnknown": MessageLookupByLibrary.simpleMessage(
      "Unknown",
    ),
    "studentReportSubmit": MessageLookupByLibrary.simpleMessage("Send report"),
    "studentReportSubtitle": MessageLookupByLibrary.simpleMessage(
      "Moderators will review it. The reported person won\'t know it was you.",
    ),
    "studentReportTitleCourse": MessageLookupByLibrary.simpleMessage(
      "Report course",
    ),
    "studentReportTitleDiscussion": MessageLookupByLibrary.simpleMessage(
      "Report post",
    ),
    "studentReportTitleReview": MessageLookupByLibrary.simpleMessage(
      "Report review",
    ),
    "studentReportTitleUser": MessageLookupByLibrary.simpleMessage(
      "Report user",
    ),
    "studentReportTypeCourse": MessageLookupByLibrary.simpleMessage("Course"),
    "studentReportTypeDiscussion": MessageLookupByLibrary.simpleMessage(
      "Forum post",
    ),
    "studentReportTypeReview": MessageLookupByLibrary.simpleMessage("Review"),
    "studentReportTypeUnknown": MessageLookupByLibrary.simpleMessage("Content"),
    "studentReportTypeUser": MessageLookupByLibrary.simpleMessage("User"),
    "studentReviewActionFailed": MessageLookupByLibrary.simpleMessage(
      "Something went wrong. Please try again.",
    ),
    "studentReviewAlreadyReviewed": MessageLookupByLibrary.simpleMessage(
      "You have already reviewed this course.",
    ),
    "studentReviewAnonymous": MessageLookupByLibrary.simpleMessage("Learner"),
    "studentReviewCancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "studentReviewCommentHint": MessageLookupByLibrary.simpleMessage(
      "Share your thoughts about the course (optional)",
    ),
    "studentReviewCount": m484,
    "studentReviewCreated": MessageLookupByLibrary.simpleMessage(
      "Review submitted. Thank you!",
    ),
    "studentReviewDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "studentReviewDeleteConfirmMessage": MessageLookupByLibrary.simpleMessage(
      "Your review will be removed from this course.",
    ),
    "studentReviewDeleteConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Delete your review?",
    ),
    "studentReviewDeleted": MessageLookupByLibrary.simpleMessage(
      "Review deleted",
    ),
    "studentReviewEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "studentReviewEditTitle": MessageLookupByLibrary.simpleMessage(
      "Edit your review",
    ),
    "studentReviewEmpty": MessageLookupByLibrary.simpleMessage(
      "This course has no reviews yet.",
    ),
    "studentReviewEnrollToWrite": MessageLookupByLibrary.simpleMessage(
      "Enroll in this course to write a review.",
    ),
    "studentReviewHelpful": m485,
    "studentReviewLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load reviews.",
    ),
    "studentReviewLoadMore": MessageLookupByLibrary.simpleMessage(
      "Load more reviews",
    ),
    "studentReviewNeedEnrollment": MessageLookupByLibrary.simpleMessage(
      "You need to enroll in this course to review it.",
    ),
    "studentReviewNotEnrolled": MessageLookupByLibrary.simpleMessage(
      "Only enrolled learners who don\'t teach this course can review it.",
    ),
    "studentReviewNotFound": MessageLookupByLibrary.simpleMessage(
      "This review no longer exists.",
    ),
    "studentReviewOwnCourse": MessageLookupByLibrary.simpleMessage(
      "You cannot review your own course.",
    ),
    "studentReviewRatingRequired": MessageLookupByLibrary.simpleMessage(
      "Pick a star rating to submit.",
    ),
    "studentReviewStarLabel": m486,
    "studentReviewSubmit": MessageLookupByLibrary.simpleMessage(
      "Submit review",
    ),
    "studentReviewUpdate": MessageLookupByLibrary.simpleMessage(
      "Update review",
    ),
    "studentReviewUpdated": MessageLookupByLibrary.simpleMessage(
      "Review updated",
    ),
    "studentReviewWriteTitle": MessageLookupByLibrary.simpleMessage(
      "Write your review",
    ),
    "studentReviewYourReview": MessageLookupByLibrary.simpleMessage(
      "Your review",
    ),
    "studentScheduleActivityCount": m487,
    "studentScheduleCategoryLabel": MessageLookupByLibrary.simpleMessage(
      "TIMETABLE",
    ),
    "studentScheduleClassCourseNotEnrolled":
        MessageLookupByLibrary.simpleMessage(
          "You are not enrolled in this class\'s course",
        ),
    "studentScheduleClassCourseNotFound": MessageLookupByLibrary.simpleMessage(
      "This class\'s course is no longer available",
    ),
    "studentScheduleDayTitle": MessageLookupByLibrary.simpleMessage(
      "Today\'s agenda",
    ),
    "studentScheduleFreeDaySubtitle": MessageLookupByLibrary.simpleMessage(
      "You have no classes today. Review on your own or take a rest!",
    ),
    "studentScheduleFreeDayTitle": MessageLookupByLibrary.simpleMessage(
      "No sessions",
    ),
    "studentScheduleLoadError": MessageLookupByLibrary.simpleMessage(
      "Unable to load schedule",
    ),
    "studentScheduleMonthEventDays": m488,
    "studentScheduleMonthYear": m489,
    "studentScheduleSelfStudyOnline": MessageLookupByLibrary.simpleMessage(
      "Online self-study",
    ),
    "studentScheduleStripDayActivities": MessageLookupByLibrary.simpleMessage(
      "activities that day",
    ),
    "studentScheduleStripEventDays": MessageLookupByLibrary.simpleMessage(
      "days with classes",
    ),
    "studentScheduleStripMonth": MessageLookupByLibrary.simpleMessage("Month"),
    "studentScheduleTeacherShort": m490,
    "studentScheduleTitle": MessageLookupByLibrary.simpleMessage("Schedule"),
    "studentScheduleTodayBadge": MessageLookupByLibrary.simpleMessage("Today"),
    "studentScheduleTypeDeadline": MessageLookupByLibrary.simpleMessage(
      "Deadline",
    ),
    "studentScheduleTypeLive": MessageLookupByLibrary.simpleMessage("Live"),
    "studentScheduleTypeQuiz": MessageLookupByLibrary.simpleMessage("Quiz"),
    "studentScheduleTypeVideo": MessageLookupByLibrary.simpleMessage("Video"),
    "studentSearchAll": MessageLookupByLibrary.simpleMessage("All"),
    "studentSearchClearAll": MessageLookupByLibrary.simpleMessage("Clear all"),
    "studentSearchCourse": MessageLookupByLibrary.simpleMessage("Course"),
    "studentSearchDiscoverReason": MessageLookupByLibrary.simpleMessage(
      "Explore this course",
    ),
    "studentSearchEmptyQuery": m491,
    "studentSearchHint": MessageLookupByLibrary.simpleMessage(
      "Search courses, lessons...",
    ),
    "studentSearchHistoryReason": MessageLookupByLibrary.simpleMessage(
      "Related to your searches",
    ),
    "studentSearchInCourse": m492,
    "studentSearchKeywordInvalid": MessageLookupByLibrary.simpleMessage(
      "Keywords must be 1 to 100 characters.",
    ),
    "studentSearchLearningReason": MessageLookupByLibrary.simpleMessage(
      "Related to your learning",
    ),
    "studentSearchLesson": MessageLookupByLibrary.simpleMessage("Lesson"),
    "studentSearchLessons": m493,
    "studentSearchLoadMore": MessageLookupByLibrary.simpleMessage(
      "Load more results",
    ),
    "studentSearchNoRecommendations": MessageLookupByLibrary.simpleMessage(
      "No course recommendations yet",
    ),
    "studentSearchNoResults": MessageLookupByLibrary.simpleMessage(
      "No results found",
    ),
    "studentSearchPartialFailed": MessageLookupByLibrary.simpleMessage(
      "Some results could not be loaded.",
    ),
    "studentSearchPersonalized": MessageLookupByLibrary.simpleMessage(
      "Personalized",
    ),
    "studentSearchQuiz": MessageLookupByLibrary.simpleMessage("Quiz"),
    "studentSearchQuizInLesson": m494,
    "studentSearchRatingReason": m495,
    "studentSearchRecent": MessageLookupByLibrary.simpleMessage(
      "Recent searches",
    ),
    "studentSearchRecommended": MessageLookupByLibrary.simpleMessage(
      "Recommended for you",
    ),
    "studentSearchResultCount": m496,
    "studentSearchSeeAllLessons": m497,
    "studentSearchSeeAllQuizzes": m498,
    "studentSearchTrendingTitle": MessageLookupByLibrary.simpleMessage(
      "Trending searches",
    ),
    "studentSectionSummary": m499,
    "studentSectionTitle": m500,
    "studentSessionExpired": MessageLookupByLibrary.simpleMessage(
      "Your session has expired. Please sign in again.",
    ),
    "studentSessionNumber": m501,
    "studentStreakBalance": MessageLookupByLibrary.simpleMessage("Balance"),
    "studentStreakBought": MessageLookupByLibrary.simpleMessage(
      "Bought 1 streak freeze",
    ),
    "studentStreakBuy": m502,
    "studentStreakDaysUnit": MessageLookupByLibrary.simpleMessage("days"),
    "studentStreakFreezeHint": MessageLookupByLibrary.simpleMessage(
      "A freeze keeps your streak when you skip one day.",
    ),
    "studentStreakFreezes": MessageLookupByLibrary.simpleMessage(
      "Streak freezes",
    ),
    "studentStreakLongest": m503,
    "studentStreakOpen": MessageLookupByLibrary.simpleMessage(
      "Open learning streak",
    ),
    "studentStreakPrice": MessageLookupByLibrary.simpleMessage(
      "Price per freeze",
    ),
    "studentStreakPurchasePending": MessageLookupByLibrary.simpleMessage(
      "Your previous purchase is processing. Try again shortly.",
    ),
    "studentStreakTitle": MessageLookupByLibrary.simpleMessage(
      "Learning streak",
    ),
    "studentTopBarMenuTooltip": MessageLookupByLibrary.simpleMessage("Menu"),
    "studentViewPublicProfile": MessageLookupByLibrary.simpleMessage(
      "View public profile",
    ),
    "studentViewPublicProfileHint": MessageLookupByLibrary.simpleMessage(
      "See what others see",
    ),
    "studentVoucherActive": MessageLookupByLibrary.simpleMessage(
      "Eligible to use",
    ),
    "studentVoucherCopied": MessageLookupByLibrary.simpleMessage("Code copied"),
    "studentVoucherCopy": MessageLookupByLibrary.simpleMessage("Copy code"),
    "studentVoucherCopyFailed": MessageLookupByLibrary.simpleMessage(
      "Could not copy. Select the code to copy manually.",
    ),
    "studentVoucherDiscount": m504,
    "studentVoucherEmpty": MessageLookupByLibrary.simpleMessage(
      "No vouchers yet",
    ),
    "studentVoucherExpired": MessageLookupByLibrary.simpleMessage("Expired"),
    "studentVoucherExpiry": m505,
    "studentVoucherHubActionFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t update the voucher. Try again.",
    ),
    "studentVoucherHubAnyOrder": MessageLookupByLibrary.simpleMessage(
      "Any order",
    ),
    "studentVoucherHubEnds": m506,
    "studentVoucherHubFirstOrder": MessageLookupByLibrary.simpleMessage(
      "First order only",
    ),
    "studentVoucherHubLeft": m507,
    "studentVoucherHubLoadError": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load vouchers",
    ),
    "studentVoucherHubMax": m508,
    "studentVoucherHubMinOrder": m509,
    "studentVoucherHubNotRemovable": MessageLookupByLibrary.simpleMessage(
      "This voucher was given to you, so it can\'t be removed.",
    ),
    "studentVoucherHubOff": MessageLookupByLibrary.simpleMessage("off"),
    "studentVoucherHubPointsUnit": MessageLookupByLibrary.simpleMessage(
      "points",
    ),
    "studentVoucherHubPublic": MessageLookupByLibrary.simpleMessage("Public"),
    "studentVoucherHubPublicEmpty": MessageLookupByLibrary.simpleMessage(
      "No public vouchers right now",
    ),
    "studentVoucherHubRemoved": MessageLookupByLibrary.simpleMessage(
      "Voucher no longer exists",
    ),
    "studentVoucherHubSave": MessageLookupByLibrary.simpleMessage("Save"),
    "studentVoucherHubSaved": MessageLookupByLibrary.simpleMessage("Saved"),
    "studentVoucherHubSavedChip": MessageLookupByLibrary.simpleMessage("Saved"),
    "studentVoucherHubSavedCount": m510,
    "studentVoucherHubSavedDone": MessageLookupByLibrary.simpleMessage(
      "Voucher saved",
    ),
    "studentVoucherHubSavedEmpty": MessageLookupByLibrary.simpleMessage(
      "No saved vouchers",
    ),
    "studentVoucherHubSavedEmptyBody": MessageLookupByLibrary.simpleMessage(
      "Save vouchers in the Public tab to use when buying.",
    ),
    "studentVoucherHubTitle": MessageLookupByLibrary.simpleMessage("Vouchers"),
    "studentVoucherHubUnsaveTooltip": MessageLookupByLibrary.simpleMessage(
      "Remove from saved",
    ),
    "studentVoucherHubUnsavedDone": MessageLookupByLibrary.simpleMessage(
      "Voucher removed",
    ),
    "studentVoucherHubUse": MessageLookupByLibrary.simpleMessage("Use now"),
    "studentVoucherInactive": MessageLookupByLibrary.simpleMessage("Inactive"),
    "studentVoucherNoData": MessageLookupByLibrary.simpleMessage(
      "Discount information unavailable",
    ),
    "studentVoucherNoExpiry": MessageLookupByLibrary.simpleMessage(
      "No expiry date",
    ),
    "studentVoucherPoints": m511,
    "studentVoucherTitle": MessageLookupByLibrary.simpleMessage("My vouchers"),
    "studentVoucherUnavailable": MessageLookupByLibrary.simpleMessage(
      "Currently unavailable",
    ),
    "studentVoucherUsageNote": MessageLookupByLibrary.simpleMessage(
      "Personal usage history is unavailable. Eligibility is checked by the server.",
    ),
    "studentVoucherWeb": MessageLookupByLibrary.simpleMessage(
      "Use when buying courses on the web.",
    ),
    "studentW1ArticleImage": MessageLookupByLibrary.simpleMessage("[Image]"),
    "studentW1ArticleImageAlt": m512,
    "studentW1ContinueCourseCompleted": MessageLookupByLibrary.simpleMessage(
      "Course completed",
    ),
    "studentW1ContinueLessonMeta": m513,
    "studentW1LessonBookmarkCourse": MessageLookupByLibrary.simpleMessage(
      "Save course",
    ),
    "studentW1LessonHeaderTitle": m514,
    "studentW1LessonUnbookmarkCourse": MessageLookupByLibrary.simpleMessage(
      "Remove course from saved",
    ),
    "studentW2AcademicJourneyLabel": MessageLookupByLibrary.simpleMessage(
      "ACADEMIC JOURNEY",
    ),
    "studentW2AcademicShort1": MessageLookupByLibrary.simpleMessage("Novice"),
    "studentW2AcademicShort2": MessageLookupByLibrary.simpleMessage(
      "Proficient",
    ),
    "studentW2AcademicShort3": MessageLookupByLibrary.simpleMessage("Rising"),
    "studentW2AcademicShort4": MessageLookupByLibrary.simpleMessage("Steady"),
    "studentW2AcademicShort5": MessageLookupByLibrary.simpleMessage("Elite"),
    "studentW2AcademicShort6": MessageLookupByLibrary.simpleMessage("Honored"),
    "studentW2AcademicShort7": MessageLookupByLibrary.simpleMessage("Erudite"),
    "studentW2AcademicShort8": MessageLookupByLibrary.simpleMessage("Scholar"),
    "studentW2AcademicTitle1": MessageLookupByLibrary.simpleMessage(
      "Novice Scholar",
    ),
    "studentW2AcademicTitle2": MessageLookupByLibrary.simpleMessage(
      "Proficient Novice",
    ),
    "studentW2AcademicTitle3": MessageLookupByLibrary.simpleMessage(
      "Rising Scholar",
    ),
    "studentW2AcademicTitle4": MessageLookupByLibrary.simpleMessage(
      "Steady Scholar",
    ),
    "studentW2AcademicTitle5": MessageLookupByLibrary.simpleMessage(
      "Elite Scholar",
    ),
    "studentW2AcademicTitle6": MessageLookupByLibrary.simpleMessage(
      "Honored Academician",
    ),
    "studentW2AcademicTitle7": MessageLookupByLibrary.simpleMessage(
      "Erudite Scholar",
    ),
    "studentW2AcademicTitle8": MessageLookupByLibrary.simpleMessage(
      "Master Scholar",
    ),
    "studentW2AcademicTitle9": MessageLookupByLibrary.simpleMessage(
      "ForteX Grand Scholar",
    ),
    "studentW2AchievementHeaderLabel": MessageLookupByLibrary.simpleMessage(
      "HALL OF ACHIEVEMENTS",
    ),
    "studentW2AchievementHeaderTitle": MessageLookupByLibrary.simpleMessage(
      "Achievements & Rewards",
    ),
    "studentW2AchievementLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load achievements",
    ),
    "studentW2AppVersion": m515,
    "studentW2BadgeCategoryEmpty": MessageLookupByLibrary.simpleMessage(
      "No badges in this category yet",
    ),
    "studentW2BadgeEarned": MessageLookupByLibrary.simpleMessage("Earned"),
    "studentW2BadgeLocked": MessageLookupByLibrary.simpleMessage("Locked"),
    "studentW2BadgeNoDescription": MessageLookupByLibrary.simpleMessage(
      "No description yet",
    ),
    "studentW2BadgePillFeat": MessageLookupByLibrary.simpleMessage("⭐ Feats"),
    "studentW2BadgePillHabit": MessageLookupByLibrary.simpleMessage("⚡ Habits"),
    "studentW2BadgePillLearning": MessageLookupByLibrary.simpleMessage(
      "📚 Learning",
    ),
    "studentW2BadgesUnlocked": m516,
    "studentW2CertificateCodeCopied": MessageLookupByLibrary.simpleMessage(
      "Certificate number copied",
    ),
    "studentW2CertificateLinkCopied": MessageLookupByLibrary.simpleMessage(
      "Certificate verification link copied",
    ),
    "studentW2CertificateOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t open the link",
    ),
    "studentW2CopyCertificateCode": MessageLookupByLibrary.simpleMessage(
      "Copy certificate number",
    ),
    "studentW2CopyFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t copy, please try again",
    ),
    "studentW2HallOfFameLabel": MessageLookupByLibrary.simpleMessage(
      "HALL OF FAME",
    ),
    "studentW2HallOfFameTitle": MessageLookupByLibrary.simpleMessage(
      "Student Honor Board",
    ),
    "studentW2InProgress": MessageLookupByLibrary.simpleMessage("In progress"),
    "studentW2LevelRoadmapTitle": MessageLookupByLibrary.simpleMessage(
      "Level Progression Map",
    ),
    "studentW2PercentComplete": m517,
    "studentW2RecentBadgesEmptyHint": MessageLookupByLibrary.simpleMessage(
      "Complete lessons to earn your first badge!",
    ),
    "studentW2RecentBadgesEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No badges unlocked yet",
    ),
    "studentW2TierBronze": MessageLookupByLibrary.simpleMessage("Bronze tier"),
    "studentW2TierGold": MessageLookupByLibrary.simpleMessage("Gold tier"),
    "studentW2TierPlatinum": MessageLookupByLibrary.simpleMessage(
      "Platinum tier",
    ),
    "studentW2TierSilver": MessageLookupByLibrary.simpleMessage("Silver tier"),
    "studentWeekdayFriday": MessageLookupByLibrary.simpleMessage("Friday"),
    "studentWeekdayMonday": MessageLookupByLibrary.simpleMessage("Monday"),
    "studentWeekdaySaturday": MessageLookupByLibrary.simpleMessage("Saturday"),
    "studentWeekdaySunday": MessageLookupByLibrary.simpleMessage("Sunday"),
    "studentWeekdayThursday": MessageLookupByLibrary.simpleMessage("Thursday"),
    "studentWeekdayTuesday": MessageLookupByLibrary.simpleMessage("Tuesday"),
    "studentWeekdayWednesday": MessageLookupByLibrary.simpleMessage(
      "Wednesday",
    ),
    "studentWishlistCourseUnavailable": MessageLookupByLibrary.simpleMessage(
      "This course is no longer available to save.",
    ),
    "studentWishlistNetworkError": MessageLookupByLibrary.simpleMessage(
      "No network connection. Please try again.",
    ),
    "studentWishlistUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Could not update your saved courses. Please try again.",
    ),
    "students": MessageLookupByLibrary.simpleMessage("Students"),
    "studyHours": MessageLookupByLibrary.simpleMessage("Study Hours"),
    "studying": MessageLookupByLibrary.simpleMessage("Studying"),
    "subscription": MessageLookupByLibrary.simpleMessage("Subscription"),
    "successRate": m8,
    "swipeToChangeProfile": MessageLookupByLibrary.simpleMessage(
      "Swipe to change profile",
    ),
    "switchProfile": MessageLookupByLibrary.simpleMessage("Switch profile"),
    "switchRole": MessageLookupByLibrary.simpleMessage("Switch Role"),
    "systemProfile": MessageLookupByLibrary.simpleMessage("System profile"),
    "systemThemeTitle": MessageLookupByLibrary.simpleMessage("System Theme"),
    "tabAchievements": MessageLookupByLibrary.simpleMessage("Achievements"),
    "tabChildren": MessageLookupByLibrary.simpleMessage("Children"),
    "tabHome": MessageLookupByLibrary.simpleMessage("Home"),
    "tabNotifications": MessageLookupByLibrary.simpleMessage("Notifications"),
    "tabOverview": MessageLookupByLibrary.simpleMessage("Overview"),
    "tabSettings": MessageLookupByLibrary.simpleMessage("Settings"),
    "takePhoto": MessageLookupByLibrary.simpleMessage("Take photo"),
    "tapToSelect": MessageLookupByLibrary.simpleMessage("Tap to select"),
    "teacherAbsenceAllClasses": MessageLookupByLibrary.simpleMessage(
      "All classes",
    ),
    "teacherAbsenceApprove": MessageLookupByLibrary.simpleMessage("Approve"),
    "teacherAbsenceApproveMessage": m518,
    "teacherAbsenceApproveTitle": MessageLookupByLibrary.simpleMessage(
      "Approve request?",
    ),
    "teacherAbsenceApproved": MessageLookupByLibrary.simpleMessage(
      "Request approved",
    ),
    "teacherAbsenceEmptyDone": MessageLookupByLibrary.simpleMessage(
      "No processed requests yet",
    ),
    "teacherAbsenceEmptyPending": MessageLookupByLibrary.simpleMessage(
      "No pending requests",
    ),
    "teacherAbsenceNoteOptional": MessageLookupByLibrary.simpleMessage(
      "Note (optional)",
    ),
    "teacherAbsenceParent": MessageLookupByLibrary.simpleMessage("Parent"),
    "teacherAbsenceReason": MessageLookupByLibrary.simpleMessage("Reason"),
    "teacherAbsenceReject": MessageLookupByLibrary.simpleMessage("Reject"),
    "teacherAbsenceRejectMessage": MessageLookupByLibrary.simpleMessage(
      "The parent will see your reason.",
    ),
    "teacherAbsenceRejectReason": MessageLookupByLibrary.simpleMessage(
      "Rejection reason",
    ),
    "teacherAbsenceRejectTitle": MessageLookupByLibrary.simpleMessage(
      "Reject request?",
    ),
    "teacherAbsenceRejected": MessageLookupByLibrary.simpleMessage(
      "Request rejected",
    ),
    "teacherAbsenceSentAt": MessageLookupByLibrary.simpleMessage("Sent"),
    "teacherAbsenceSession": MessageLookupByLibrary.simpleMessage("Session"),
    "teacherAbsenceTabDone": MessageLookupByLibrary.simpleMessage("Processed"),
    "teacherAbsenceTabPending": MessageLookupByLibrary.simpleMessage("Pending"),
    "teacherAbsenceTitle": MessageLookupByLibrary.simpleMessage(
      "Absence requests",
    ),
    "teacherAbsenceYourNote": MessageLookupByLibrary.simpleMessage("Your note"),
    "teacherAccountEarnings": MessageLookupByLibrary.simpleMessage("Earnings"),
    "teacherAccountProfessional": MessageLookupByLibrary.simpleMessage(
      "Teaching profile",
    ),
    "teacherAccountPublicProfile": MessageLookupByLibrary.simpleMessage(
      "Public profile",
    ),
    "teacherAccountPublicProfileSub": MessageLookupByLibrary.simpleMessage(
      "What students see",
    ),
    "teacherAccountTeaching": MessageLookupByLibrary.simpleMessage("Teaching"),
    "teacherAdvancedContestsSubtitle": MessageLookupByLibrary.simpleMessage(
      "Create contests from question sets and submit for review",
    ),
    "teacherAdvancedContestsTitle": MessageLookupByLibrary.simpleMessage(
      "My contests",
    ),
    "teacherAdvancedDiscussionsSubtitle": MessageLookupByLibrary.simpleMessage(
      "Questions and learning discussions",
    ),
    "teacherAdvancedDiscussionsTitle": MessageLookupByLibrary.simpleMessage(
      "Discussions & Q&A",
    ),
    "teacherAdvancedIntro": MessageLookupByLibrary.simpleMessage(
      "Choose tools for your sessions and content.",
    ),
    "teacherAdvancedIntroClass": MessageLookupByLibrary.simpleMessage(
      "Tools for the class you\'re viewing.",
    ),
    "teacherAdvancedLiveSubtitle": MessageLookupByLibrary.simpleMessage(
      "Live schedule and classrooms",
    ),
    "teacherAdvancedLiveTitle": MessageLookupByLibrary.simpleMessage(
      "Online classroom",
    ),
    "teacherAdvancedMaterialsSection": MessageLookupByLibrary.simpleMessage(
      "Personal materials",
    ),
    "teacherAdvancedMessagesSubtitle": MessageLookupByLibrary.simpleMessage(
      "Chat with students",
    ),
    "teacherAdvancedMessagesTitle": MessageLookupByLibrary.simpleMessage(
      "Messages",
    ),
    "teacherAdvancedTeachingSection": MessageLookupByLibrary.simpleMessage(
      "Teaching and communication",
    ),
    "teacherAdvancedTitle": MessageLookupByLibrary.simpleMessage(
      "Teaching tools",
    ),
    "teacherAdvancedVideoSubtitle": MessageLookupByLibrary.simpleMessage(
      "Upload videos and resume unfinished sessions",
    ),
    "teacherAdvancedVideoTitle": MessageLookupByLibrary.simpleMessage(
      "Lecture videos",
    ),
    "teacherAiApproveTitle": MessageLookupByLibrary.simpleMessage(
      "Approve absence request",
    ),
    "teacherAiCancelTitle": MessageLookupByLibrary.simpleMessage(
      "Cancel this session?",
    ),
    "teacherAiCancelledToast": MessageLookupByLibrary.simpleMessage(
      "Session cancelled",
    ),
    "teacherAiEmptyBody": MessageLookupByLibrary.simpleMessage(
      "See your classes, schedule, assignments and absence requests, and get suggestions. The assistant only suggests; nothing happens until you confirm.",
    ),
    "teacherAiEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Teaching assistant",
    ),
    "teacherAiEntrySubtitle": MessageLookupByLibrary.simpleMessage(
      "Students to watch, absence requests, missing work",
    ),
    "teacherAiEntryTitle": MessageLookupByLibrary.simpleMessage(
      "Ask the assistant about this class",
    ),
    "teacherAiExtendConfirm": MessageLookupByLibrary.simpleMessage("Extend"),
    "teacherAiExtendNewDeadline": MessageLookupByLibrary.simpleMessage(
      "New deadline",
    ),
    "teacherAiExtendPast": MessageLookupByLibrary.simpleMessage(
      "The new deadline must be in the future",
    ),
    "teacherAiExtendTitle": MessageLookupByLibrary.simpleMessage(
      "Extend the deadline",
    ),
    "teacherAiExtendedToast": MessageLookupByLibrary.simpleMessage(
      "Deadline extended",
    ),
    "teacherAiInputHint": MessageLookupByLibrary.simpleMessage(
      "Ask about classes, schedule, assignments…",
    ),
    "teacherAiOpen": MessageLookupByLibrary.simpleMessage("Ask the assistant"),
    "teacherAiOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t open this item",
    ),
    "teacherAiRejectTitle": MessageLookupByLibrary.simpleMessage(
      "Reject absence request",
    ),
    "teacherAiRemoveClass": MessageLookupByLibrary.simpleMessage(
      "Ask in general instead",
    ),
    "teacherAiSendToParent": MessageLookupByLibrary.simpleMessage(
      "Sent as a direct message to the parent",
    ),
    "teacherAiSendToStudent": MessageLookupByLibrary.simpleMessage(
      "Sent as a direct message to the student",
    ),
    "teacherAiSentApproved": MessageLookupByLibrary.simpleMessage(
      "Absence request approved",
    ),
    "teacherAiSentCancelled": MessageLookupByLibrary.simpleMessage(
      "Session cancelled",
    ),
    "teacherAiSentExtended": MessageLookupByLibrary.simpleMessage(
      "Deadline extended",
    ),
    "teacherAiSentLeave": MessageLookupByLibrary.simpleMessage(
      "Leave request sent",
    ),
    "teacherAiSentRejected": MessageLookupByLibrary.simpleMessage(
      "Absence request rejected",
    ),
    "teacherAiSentRescheduled": MessageLookupByLibrary.simpleMessage(
      "Session rescheduled",
    ),
    "teacherAiSentSessionCreated": MessageLookupByLibrary.simpleMessage(
      "Session created",
    ),
    "teacherAiSentStarted": MessageLookupByLibrary.simpleMessage(
      "Live class started",
    ),
    "teacherAiSessionCreate": MessageLookupByLibrary.simpleMessage(
      "Create session",
    ),
    "teacherAiSessionCreateTitle": MessageLookupByLibrary.simpleMessage(
      "Create a class session",
    ),
    "teacherAiSessionCreatedToast": MessageLookupByLibrary.simpleMessage(
      "Session created",
    ),
    "teacherAiSessionDate": MessageLookupByLibrary.simpleMessage("Date"),
    "teacherAiSessionFrom": MessageLookupByLibrary.simpleMessage("From"),
    "teacherAiSessionReschedule": MessageLookupByLibrary.simpleMessage(
      "Reschedule",
    ),
    "teacherAiSessionRescheduleTitle": MessageLookupByLibrary.simpleMessage(
      "Reschedule session",
    ),
    "teacherAiSessionRescheduledToast": MessageLookupByLibrary.simpleMessage(
      "Session rescheduled",
    ),
    "teacherAiSessionTo": MessageLookupByLibrary.simpleMessage("To"),
    "teacherAiSessionTopic": MessageLookupByLibrary.simpleMessage("Topic"),
    "teacherAiSuggestAbsences": MessageLookupByLibrary.simpleMessage(
      "Any absence requests waiting for review?",
    ),
    "teacherAiSuggestDeadlines": MessageLookupByLibrary.simpleMessage(
      "Which assignments are due soon with many missing submissions?",
    ),
    "teacherAiSuggestStudents": MessageLookupByLibrary.simpleMessage(
      "Which classes have students to watch?",
    ),
    "teacherAiSuggestToday": MessageLookupByLibrary.simpleMessage(
      "Which classes do I teach today?",
    ),
    "teacherAiThinking": MessageLookupByLibrary.simpleMessage(
      "Checking your classes and schedule…",
    ),
    "teacherAiThisClass": MessageLookupByLibrary.simpleMessage("This class"),
    "teacherAiTitle": MessageLookupByLibrary.simpleMessage("Assistant"),
    "teacherApplicantApprovedMessage": MessageLookupByLibrary.simpleMessage(
      "Your profile has been approved. Refresh your session to start teaching.",
    ),
    "teacherApplicantCertificate": m519,
    "teacherApplicantCertificateLabel": MessageLookupByLibrary.simpleMessage(
      "Certificates",
    ),
    "teacherApplicantCheckUpdates": MessageLookupByLibrary.simpleMessage(
      "Check for updates",
    ),
    "teacherApplicantCompleteProfile": MessageLookupByLibrary.simpleMessage(
      "Complete profile",
    ),
    "teacherApplicantCompleteTitle": MessageLookupByLibrary.simpleMessage(
      "Complete your teacher profile",
    ),
    "teacherApplicantDefaultMessage": MessageLookupByLibrary.simpleMessage(
      "Provide your specialization, education, experience and certificates to submit for review.",
    ),
    "teacherApplicantEditProfile": MessageLookupByLibrary.simpleMessage(
      "Edit profile",
    ),
    "teacherApplicantOtherRoles": MessageLookupByLibrary.simpleMessage(
      "Other roles",
    ),
    "teacherApplicantPendingMessage": MessageLookupByLibrary.simpleMessage(
      "Your profile is under review. You can view what you submitted and check for updates.",
    ),
    "teacherApplicantReasonTitle": MessageLookupByLibrary.simpleMessage(
      "Reason",
    ),
    "teacherApplicantRejectedCanResubmit": MessageLookupByLibrary.simpleMessage(
      "Update your information based on the feedback, save your profile, then resubmit.",
    ),
    "teacherApplicantRejectedNoResubmit": MessageLookupByLibrary.simpleMessage(
      "Your profile has no resubmissions left. You can still view your information and use other roles.",
    ),
    "teacherApplicantRejectionReason": m520,
    "teacherApplicantResubmissionCount": m521,
    "teacherApplicantResubmit": MessageLookupByLibrary.simpleMessage(
      "Resubmit profile",
    ),
    "teacherApplicantRoleNotReady": MessageLookupByLibrary.simpleMessage(
      "Your teacher access hasn\'t been updated yet. Please try again or sign in again.",
    ),
    "teacherApplicantSending": MessageLookupByLibrary.simpleMessage(
      "Submitting…",
    ),
    "teacherApplicantStartTeaching": MessageLookupByLibrary.simpleMessage(
      "Start teaching",
    ),
    "teacherApplicantStatusNotSent": MessageLookupByLibrary.simpleMessage(
      "Not submitted",
    ),
    "teacherApplicantTitle": MessageLookupByLibrary.simpleMessage(
      "Teaching application",
    ),
    "teacherApplicantUpdating": MessageLookupByLibrary.simpleMessage(
      "Updating…",
    ),
    "teacherApplicantYears": m522,
    "teacherArticleBold": MessageLookupByLibrary.simpleMessage("Bold"),
    "teacherArticleBullets": MessageLookupByLibrary.simpleMessage(
      "Bulleted list",
    ),
    "teacherArticleCode": MessageLookupByLibrary.simpleMessage("Code block"),
    "teacherArticleCompose": MessageLookupByLibrary.simpleMessage("Write"),
    "teacherArticleEmpty": MessageLookupByLibrary.simpleMessage(
      "No content yet.",
    ),
    "teacherArticleHeading": MessageLookupByLibrary.simpleMessage("Heading"),
    "teacherArticleHelper": MessageLookupByLibrary.simpleMessage(
      "Select text, then tap a format button",
    ),
    "teacherArticleImage": MessageLookupByLibrary.simpleMessage("Image"),
    "teacherArticleImageFailed": MessageLookupByLibrary.simpleMessage(
      "Image can\'t be shown",
    ),
    "teacherArticleInsert": MessageLookupByLibrary.simpleMessage("Insert"),
    "teacherArticleItalic": MessageLookupByLibrary.simpleMessage("Italic"),
    "teacherArticleLink": MessageLookupByLibrary.simpleMessage("Link"),
    "teacherArticleNumbers": MessageLookupByLibrary.simpleMessage(
      "Numbered list",
    ),
    "teacherArticlePreview": MessageLookupByLibrary.simpleMessage("Preview"),
    "teacherArticlePreviewNote": MessageLookupByLibrary.simpleMessage(
      "Text preview · HTML formatting is kept when saved",
    ),
    "teacherArticleUrlInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter an http(s) link",
    ),
    "teacherAssignmentAllow": MessageLookupByLibrary.simpleMessage("Allow"),
    "teacherAssignmentAllowLateInvalid": MessageLookupByLibrary.simpleMessage(
      "Allow late submissions accepts true or false.",
    ),
    "teacherAssignmentAvgScore": MessageLookupByLibrary.simpleMessage(
      "avg score",
    ),
    "teacherAssignmentCreate": MessageLookupByLibrary.simpleMessage(
      "Create assignment",
    ),
    "teacherAssignmentCreateInvalidTitle": MessageLookupByLibrary.simpleMessage(
      "Enter a title of at least 3 characters and the problem statement.",
    ),
    "teacherAssignmentDeadline": m523,
    "teacherAssignmentDeadlineAfterStart": MessageLookupByLibrary.simpleMessage(
      "The deadline must be after the start time.",
    ),
    "teacherAssignmentDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Assignment details",
    ),
    "teacherAssignmentDisallow": MessageLookupByLibrary.simpleMessage(
      "Don\'t allow",
    ),
    "teacherAssignmentDraft": MessageLookupByLibrary.simpleMessage("Draft"),
    "teacherAssignmentEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "teacherAssignmentEditInvalid": MessageLookupByLibrary.simpleMessage(
      "Fill in both the title and content.",
    ),
    "teacherAssignmentEditTitle": MessageLookupByLibrary.simpleMessage(
      "Edit assignment content",
    ),
    "teacherAssignmentEmpty": MessageLookupByLibrary.simpleMessage(
      "No coding assignments yet.",
    ),
    "teacherAssignmentFieldAllowLate": MessageLookupByLibrary.simpleMessage(
      "Allow late submissions",
    ),
    "teacherAssignmentFieldContent": MessageLookupByLibrary.simpleMessage(
      "Problem statement",
    ),
    "teacherAssignmentFieldDeadline": MessageLookupByLibrary.simpleMessage(
      "Deadline",
    ),
    "teacherAssignmentFieldDifficulty": MessageLookupByLibrary.simpleMessage(
      "Difficulty",
    ),
    "teacherAssignmentFieldGracePeriod": MessageLookupByLibrary.simpleMessage(
      "Grace period (minutes)",
    ),
    "teacherAssignmentFieldLanguages": MessageLookupByLibrary.simpleMessage(
      "Languages (comma-separated)",
    ),
    "teacherAssignmentFieldLatePenalty": MessageLookupByLibrary.simpleMessage(
      "Late penalty (%)",
    ),
    "teacherAssignmentFieldMaxLateDays": MessageLookupByLibrary.simpleMessage(
      "Maximum late days",
    ),
    "teacherAssignmentFieldStart": MessageLookupByLibrary.simpleMessage(
      "Start",
    ),
    "teacherAssignmentFieldStarterCode": MessageLookupByLibrary.simpleMessage(
      "Starter code",
    ),
    "teacherAssignmentFieldTitle": MessageLookupByLibrary.simpleMessage(
      "Title",
    ),
    "teacherAssignmentFieldType": MessageLookupByLibrary.simpleMessage(
      "Assignment type",
    ),
    "teacherAssignmentInvalidDifficulty": MessageLookupByLibrary.simpleMessage(
      "Invalid difficulty.",
    ),
    "teacherAssignmentInvalidTimes": MessageLookupByLibrary.simpleMessage(
      "Please choose the start time and deadline again.",
    ),
    "teacherAssignmentLanguage": MessageLookupByLibrary.simpleMessage(
      "Languages",
    ),
    "teacherAssignmentLanguageRequired": MessageLookupByLibrary.simpleMessage(
      "Choose at least one language.",
    ),
    "teacherAssignmentLanguages": m524,
    "teacherAssignmentLate": MessageLookupByLibrary.simpleMessage(
      "Late submission",
    ),
    "teacherAssignmentLateSummary": m525,
    "teacherAssignmentLateValue": m526,
    "teacherAssignmentListTitle": MessageLookupByLibrary.simpleMessage(
      "Coding assignments",
    ),
    "teacherAssignmentNewTitle": MessageLookupByLibrary.simpleMessage(
      "New coding assignment",
    ),
    "teacherAssignmentNoDeadline": MessageLookupByLibrary.simpleMessage(
      "No deadline set",
    ),
    "teacherAssignmentNotSubmitted": MessageLookupByLibrary.simpleMessage(
      "not submitted",
    ),
    "teacherAssignmentNotSubmittedLabel": MessageLookupByLibrary.simpleMessage(
      "Not submitted",
    ),
    "teacherAssignmentPickDate": MessageLookupByLibrary.simpleMessage(
      "Pick date",
    ),
    "teacherAssignmentPublish": MessageLookupByLibrary.simpleMessage("Publish"),
    "teacherAssignmentPublishConfirm": MessageLookupByLibrary.simpleMessage(
      "Publish this assignment to students?",
    ),
    "teacherAssignmentPublished": MessageLookupByLibrary.simpleMessage(
      "Published",
    ),
    "teacherAssignmentPublishedToast": MessageLookupByLibrary.simpleMessage(
      "Assignment published",
    ),
    "teacherAssignmentSaveDraft": MessageLookupByLibrary.simpleMessage(
      "Save draft",
    ),
    "teacherAssignmentSaved": MessageLookupByLibrary.simpleMessage("Saved"),
    "teacherAssignmentStartDate": MessageLookupByLibrary.simpleMessage(
      "Start date",
    ),
    "teacherAssignmentStatement": MessageLookupByLibrary.simpleMessage(
      "Problem",
    ),
    "teacherAssignmentSubmissionList": MessageLookupByLibrary.simpleMessage(
      "Submissions",
    ),
    "teacherAssignmentSubmissions": MessageLookupByLibrary.simpleMessage(
      "Submissions",
    ),
    "teacherAssignmentSubmissionsHint": MessageLookupByLibrary.simpleMessage(
      "Each row is one submission, not one student.",
    ),
    "teacherAssignmentSubmitted": MessageLookupByLibrary.simpleMessage(
      "submitted",
    ),
    "teacherAssignmentTestcases": MessageLookupByLibrary.simpleMessage(
      "Testcases",
    ),
    "teacherAssignmentTime": MessageLookupByLibrary.simpleMessage("Time"),
    "teacherAssignmentTypeHomework": MessageLookupByLibrary.simpleMessage(
      "Homework",
    ),
    "teacherAssignmentTypeProject": MessageLookupByLibrary.simpleMessage(
      "Project",
    ),
    "teacherAssignmentUnpublish": MessageLookupByLibrary.simpleMessage(
      "Unpublish",
    ),
    "teacherAssignmentUnpublishAction": MessageLookupByLibrary.simpleMessage(
      "Unpublish",
    ),
    "teacherAssignmentUnpublishConfirm": MessageLookupByLibrary.simpleMessage(
      "Unpublish this assignment?",
    ),
    "teacherAssignmentUnpublishMessage": MessageLookupByLibrary.simpleMessage(
      "Students will no longer see this assignment. Submissions are kept.",
    ),
    "teacherAssignmentViewSubmissions": m527,
    "teacherAssignmentsClosed": MessageLookupByLibrary.simpleMessage("Closed"),
    "teacherAssignmentsDue": m528,
    "teacherAssignmentsOpen": MessageLookupByLibrary.simpleMessage("Open"),
    "teacherAssignmentsPickClass": MessageLookupByLibrary.simpleMessage(
      "Choose a class",
    ),
    "teacherAssignmentsTitle": MessageLookupByLibrary.simpleMessage(
      "Assignments",
    ),
    "teacherAttAll": m529,
    "teacherAttAllPresent": MessageLookupByLibrary.simpleMessage(
      "Whole class present",
    ),
    "teacherAttAllPresentDone": m530,
    "teacherAttAllPresentHint": MessageLookupByLibrary.simpleMessage(
      "Then tap absent or late students to change them.",
    ),
    "teacherAttConflictLoad": MessageLookupByLibrary.simpleMessage(
      "Load latest",
    ),
    "teacherAttConflictMessage": MessageLookupByLibrary.simpleMessage(
      "Someone else just saved this session. Load the latest, then change only the students you need.",
    ),
    "teacherAttConflictTitle": MessageLookupByLibrary.simpleMessage(
      "Attendance already saved",
    ),
    "teacherAttCountAbsent": m531,
    "teacherAttCountExcused": m532,
    "teacherAttCountLate": m533,
    "teacherAttCountPresent": m534,
    "teacherAttExceptions": m535,
    "teacherAttExcusedByRequest": MessageLookupByLibrary.simpleMessage(
      "Approved absence request",
    ),
    "teacherAttFailedBanner": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t send · data is kept on this device",
    ),
    "teacherAttLate": MessageLookupByLibrary.simpleMessage("Late"),
    "teacherAttLocalSaved": MessageLookupByLibrary.simpleMessage(
      "Saved on this device",
    ),
    "teacherAttNoPermission": MessageLookupByLibrary.simpleMessage(
      "You can only view attendance for this session.",
    ),
    "teacherAttNoStudents": MessageLookupByLibrary.simpleMessage(
      "This class has no students yet",
    ),
    "teacherAttNotStarted": m536,
    "teacherAttNoteOptional": MessageLookupByLibrary.simpleMessage(
      "Note (optional)",
    ),
    "teacherAttOfflineBanner": MessageLookupByLibrary.simpleMessage(
      "Offline · you can keep marking, saved on this device",
    ),
    "teacherAttPendingBanner": MessageLookupByLibrary.simpleMessage(
      "Saved on this device · sends automatically when online",
    ),
    "teacherAttPendingButton": MessageLookupByLibrary.simpleMessage(
      "Waiting to send…",
    ),
    "teacherAttRemaining": m537,
    "teacherAttRetry": MessageLookupByLibrary.simpleMessage("Retry sending"),
    "teacherAttRowHint": m538,
    "teacherAttSaveWhenOnline": MessageLookupByLibrary.simpleMessage(
      "Save when online",
    ),
    "teacherAttSearch": MessageLookupByLibrary.simpleMessage("Search students"),
    "teacherAttSetAll": MessageLookupByLibrary.simpleMessage("Set whole class"),
    "teacherAttSetAllMessage": m539,
    "teacherAttStay": MessageLookupByLibrary.simpleMessage("Keep editing"),
    "teacherAttUnmarked": MessageLookupByLibrary.simpleMessage("Not marked"),
    "teacherAttachActions": MessageLookupByLibrary.simpleMessage(
      "Material actions",
    ),
    "teacherAttachDeleteBody": m540,
    "teacherAttachDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Delete material?",
    ),
    "teacherAttachDismiss": MessageLookupByLibrary.simpleMessage("Remove"),
    "teacherAttachEmpty": MessageLookupByLibrary.simpleMessage(
      "No materials yet.",
    ),
    "teacherAttachNotOwner": MessageLookupByLibrary.simpleMessage(
      "Only the course owner can change materials",
    ),
    "teacherAttachOpen": MessageLookupByLibrary.simpleMessage("Open"),
    "teacherAttachOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t open the file",
    ),
    "teacherAttachPickFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t read the file",
    ),
    "teacherAttachSizeError": MessageLookupByLibrary.simpleMessage(
      "File is larger than 4 MB",
    ),
    "teacherAttachTitle": MessageLookupByLibrary.simpleMessage("Materials"),
    "teacherAttachTitleCount": m541,
    "teacherAttachTypeError": MessageLookupByLibrary.simpleMessage(
      "Only PDF, docx, xlsx, pptx, zip, txt, png, jpg",
    ),
    "teacherAttachUpload": MessageLookupByLibrary.simpleMessage(
      "Upload material",
    ),
    "teacherAttachUploading": MessageLookupByLibrary.simpleMessage(
      "Uploading…",
    ),
    "teacherAttendanceAbsent": MessageLookupByLibrary.simpleMessage("Absent"),
    "teacherAttendanceAddNote": MessageLookupByLibrary.simpleMessage(
      "Add note",
    ),
    "teacherAttendanceApply": MessageLookupByLibrary.simpleMessage("Apply"),
    "teacherAttendanceExcused": MessageLookupByLibrary.simpleMessage("Excused"),
    "teacherAttendanceLate": MessageLookupByLibrary.simpleMessage("Late"),
    "teacherAttendanceMarkAll": MessageLookupByLibrary.simpleMessage(
      "Mark all",
    ),
    "teacherAttendanceMarkAllPresent": MessageLookupByLibrary.simpleMessage(
      "Mark all present",
    ),
    "teacherAttendanceNoStudents": MessageLookupByLibrary.simpleMessage(
      "This class has no students yet.",
    ),
    "teacherAttendanceNotMarked": MessageLookupByLibrary.simpleMessage(
      "Not marked",
    ),
    "teacherAttendanceNoteLabel": MessageLookupByLibrary.simpleMessage(
      "Attendance note",
    ),
    "teacherAttendanceNoteTitle": m542,
    "teacherAttendanceOverwriteMessage": MessageLookupByLibrary.simpleMessage(
      "Marked statuses will change to Present. Changes are only recorded when you tap Save.",
    ),
    "teacherAttendanceOverwriteTitle": MessageLookupByLibrary.simpleMessage(
      "Overwrite selected attendance?",
    ),
    "teacherAttendancePresent": MessageLookupByLibrary.simpleMessage("Present"),
    "teacherAttendanceSave": MessageLookupByLibrary.simpleMessage(
      "Save attendance",
    ),
    "teacherAttendanceSaveAndBack": MessageLookupByLibrary.simpleMessage(
      "Save and go back",
    ),
    "teacherAttendanceSaveUncertain": m543,
    "teacherAttendanceSaved": MessageLookupByLibrary.simpleMessage(
      "Attendance saved.",
    ),
    "teacherAttendanceSearch": MessageLookupByLibrary.simpleMessage(
      "Search students",
    ),
    "teacherAttendanceSelectStatusFirst": MessageLookupByLibrary.simpleMessage(
      "Select a status before adding a note.",
    ),
    "teacherAttendanceSummary": m544,
    "teacherAttendanceUnsavedMessage": MessageLookupByLibrary.simpleMessage(
      "Save attendance before leaving the session?",
    ),
    "teacherAttendanceUnsavedSuffix": MessageLookupByLibrary.simpleMessage(
      " · Unsaved",
    ),
    "teacherAttendanceUnsavedTitle": MessageLookupByLibrary.simpleMessage(
      "Unsaved attendance",
    ),
    "teacherBoardConflict": MessageLookupByLibrary.simpleMessage(
      "The board was changed by someone else. Reload before drawing again.",
    ),
    "teacherBoardLock": MessageLookupByLibrary.simpleMessage(
      "Lock student drawing",
    ),
    "teacherBoardLocked": MessageLookupByLibrary.simpleMessage(
      "Student drawing is locked.",
    ),
    "teacherBoardNote": MessageLookupByLibrary.simpleMessage(
      "Freehand strokes are shown in the app. Other content types are kept when saving.",
    ),
    "teacherBoardSave": MessageLookupByLibrary.simpleMessage("Save board"),
    "teacherBoardUnlock": MessageLookupByLibrary.simpleMessage("Allow drawing"),
    "teacherBoardUnlocked": MessageLookupByLibrary.simpleMessage(
      "Student drawing is unlocked.",
    ),
    "teacherBoardUnsaved": MessageLookupByLibrary.simpleMessage(
      "There are unsaved strokes.",
    ),
    "teacherCategoryLabel": MessageLookupByLibrary.simpleMessage(
      "40STUDY TEACHER",
    ),
    "teacherClassAbsencePending": m545,
    "teacherClassAdd": MessageLookupByLibrary.simpleMessage("Add"),
    "teacherClassAddSchedule": MessageLookupByLibrary.simpleMessage(
      "Add schedule",
    ),
    "teacherClassAddSession": MessageLookupByLibrary.simpleMessage("+ Session"),
    "teacherClassAddStudent": MessageLookupByLibrary.simpleMessage(
      "Add student",
    ),
    "teacherClassAddTeacher": MessageLookupByLibrary.simpleMessage(
      "Add teacher",
    ),
    "teacherClassAdded": MessageLookupByLibrary.simpleMessage("Added to class"),
    "teacherClassArchiveNote": MessageLookupByLibrary.simpleMessage(
      "Archiving makes class operations read-only.",
    ),
    "teacherClassArchivedNote": MessageLookupByLibrary.simpleMessage(
      "This class is archived. You can look up information but can\'t make changes.",
    ),
    "teacherClassArchivedReadOnly": MessageLookupByLibrary.simpleMessage(
      "Class archived, view only.",
    ),
    "teacherClassAssignedTeachers": MessageLookupByLibrary.simpleMessage(
      "Assigned teachers",
    ),
    "teacherClassAssignmentDue": m546,
    "teacherClassAttAbsent": m547,
    "teacherClassAttAbsentLower": m548,
    "teacherClassAttAttention": MessageLookupByLibrary.simpleMessage(
      "need attention",
    ),
    "teacherClassAttAttentionChip": m549,
    "teacherClassAttBySession": MessageLookupByLibrary.simpleMessage(
      "By session",
    ),
    "teacherClassAttByStudent": MessageLookupByLibrary.simpleMessage(
      "By student",
    ),
    "teacherClassAttEmpty": MessageLookupByLibrary.simpleMessage(
      "No sessions held yet",
    ),
    "teacherClassAttExcused": m550,
    "teacherClassAttExcusedLower": m551,
    "teacherClassAttFull": MessageLookupByLibrary.simpleMessage(
      "Full attendance",
    ),
    "teacherClassAttLate": m552,
    "teacherClassAttLateLower": m553,
    "teacherClassAttMissing": m554,
    "teacherClassAttNoAttention": MessageLookupByLibrary.simpleMessage(
      "Everyone is above 90%",
    ),
    "teacherClassAttNoData": MessageLookupByLibrary.simpleMessage(
      "Not marked yet",
    ),
    "teacherClassAttPresent": MessageLookupByLibrary.simpleMessage("present"),
    "teacherClassAttSessionSummary": m555,
    "teacherClassAttSessions": MessageLookupByLibrary.simpleMessage("sessions"),
    "teacherClassAttStudentSummary": m556,
    "teacherClassAttTitle": m557,
    "teacherClassAttTitleShort": MessageLookupByLibrary.simpleMessage(
      "Attendance",
    ),
    "teacherClassAttendanceRow": MessageLookupByLibrary.simpleMessage(
      "Term attendance",
    ),
    "teacherClassCardStudentCount": m558,
    "teacherClassCardView": MessageLookupByLibrary.simpleMessage("View class"),
    "teacherClassCreatePersonal": MessageLookupByLibrary.simpleMessage(
      "Create personal class",
    ),
    "teacherClassCreateSession": MessageLookupByLibrary.simpleMessage(
      "Create session",
    ),
    "teacherClassDateInvalid": MessageLookupByLibrary.simpleMessage(
      "End date must not be before the start date.",
    ),
    "teacherClassDeleteRecurring": MessageLookupByLibrary.simpleMessage(
      "Delete recurring schedule",
    ),
    "teacherClassDeleteSchedule": MessageLookupByLibrary.simpleMessage(
      "Delete schedule",
    ),
    "teacherClassDeleteScheduleMessage": MessageLookupByLibrary.simpleMessage(
      "Sessions already created are managed separately. Review and cancel each session if needed.",
    ),
    "teacherClassDeleteScheduleTitle": MessageLookupByLibrary.simpleMessage(
      "Delete recurring schedule?",
    ),
    "teacherClassDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Class details",
    ),
    "teacherClassEditShort": MessageLookupByLibrary.simpleMessage("Edit class"),
    "teacherClassEditTitle": MessageLookupByLibrary.simpleMessage("Edit class"),
    "teacherClassEditorDraftNote": MessageLookupByLibrary.simpleMessage(
      "New classes start as drafts. After creating one, assign teachers so the class appears in schedules and assignment lists.",
    ),
    "teacherClassEditorUnsavedTitle": MessageLookupByLibrary.simpleMessage(
      "Unsaved class information",
    ),
    "teacherClassEnd": MessageLookupByLibrary.simpleMessage("Ends"),
    "teacherClassEnrolledDate": m559,
    "teacherClassEnrollmentStatus": m560,
    "teacherClassFallbackName": MessageLookupByLibrary.simpleMessage("Class"),
    "teacherClassFieldDescription": MessageLookupByLibrary.simpleMessage(
      "Description",
    ),
    "teacherClassFieldMaxStudents": MessageLookupByLibrary.simpleMessage(
      "Maximum students (optional)",
    ),
    "teacherClassFieldMaxStudentsInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a positive whole number.",
    ),
    "teacherClassFieldName": MessageLookupByLibrary.simpleMessage("Class name"),
    "teacherClassFieldNameInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter at least 2 characters.",
    ),
    "teacherClassFixedSchedule": MessageLookupByLibrary.simpleMessage(
      "Fixed schedule",
    ),
    "teacherClassGeneralInfo": MessageLookupByLibrary.simpleMessage(
      "General information",
    ),
    "teacherClassGenerateSessions": MessageLookupByLibrary.simpleMessage(
      "Generate sessions from schedule",
    ),
    "teacherClassGradebookRow": MessageLookupByLibrary.simpleMessage(
      "Gradebook",
    ),
    "teacherClassGradebookSub": m561,
    "teacherClassJoinedOn": m562,
    "teacherClassManageStudents": MessageLookupByLibrary.simpleMessage(
      "Manage students",
    ),
    "teacherClassMonthShort": m563,
    "teacherClassMoreActions": MessageLookupByLibrary.simpleMessage(
      "More actions",
    ),
    "teacherClassNew": MessageLookupByLibrary.simpleMessage("New"),
    "teacherClassNextSession": MessageLookupByLibrary.simpleMessage(
      "Next session",
    ),
    "teacherClassNoEditPermission": MessageLookupByLibrary.simpleMessage(
      "You don\'t have permission to edit this class.",
    ),
    "teacherClassNoSchedules": MessageLookupByLibrary.simpleMessage(
      "No recurring schedule yet.",
    ),
    "teacherClassNoSessions": MessageLookupByLibrary.simpleMessage(
      "No sessions yet.",
    ),
    "teacherClassNoStudents": MessageLookupByLibrary.simpleMessage(
      "This class has no students yet.",
    ),
    "teacherClassNoTeachers": MessageLookupByLibrary.simpleMessage(
      "No teachers assigned to this class yet.",
    ),
    "teacherClassOpensAt": m564,
    "teacherClassPast": MessageLookupByLibrary.simpleMessage("Held"),
    "teacherClassPendingRequests": m565,
    "teacherClassReadOnly": MessageLookupByLibrary.simpleMessage("View only"),
    "teacherClassRecurringSchedules": MessageLookupByLibrary.simpleMessage(
      "Recurring schedule",
    ),
    "teacherClassRemoveMessage": MessageLookupByLibrary.simpleMessage(
      "You can add them again later.",
    ),
    "teacherClassRemoveTitle": m566,
    "teacherClassRemoved": MessageLookupByLibrary.simpleMessage(
      "Removed from class",
    ),
    "teacherClassSave": MessageLookupByLibrary.simpleMessage("Save class"),
    "teacherClassSaved": MessageLookupByLibrary.simpleMessage("Class saved"),
    "teacherClassScheduleActions": MessageLookupByLibrary.simpleMessage(
      "Schedule actions",
    ),
    "teacherClassScheduleActive": MessageLookupByLibrary.simpleMessage(
      "Active",
    ),
    "teacherClassScheduleInactive": MessageLookupByLibrary.simpleMessage(
      "Inactive",
    ),
    "teacherClassSearchPeople": MessageLookupByLibrary.simpleMessage(
      "Search by name",
    ),
    "teacherClassSessionFallback": MessageLookupByLibrary.simpleMessage(
      "Session",
    ),
    "teacherClassSessionLabel": m567,
    "teacherClassSessionTitle": m568,
    "teacherClassStart": MessageLookupByLibrary.simpleMessage("Starts"),
    "teacherClassStatAssignments": MessageLookupByLibrary.simpleMessage(
      "assignments",
    ),
    "teacherClassStatStudents": MessageLookupByLibrary.simpleMessage(
      "students",
    ),
    "teacherClassStatTaught": MessageLookupByLibrary.simpleMessage(
      "sessions taught",
    ),
    "teacherClassStudentActive": MessageLookupByLibrary.simpleMessage(
      "Studying",
    ),
    "teacherClassStudentJoined": m569,
    "teacherClassStudentsCount": m570,
    "teacherClassStudentsInClass": MessageLookupByLibrary.simpleMessage(
      "Students in class",
    ),
    "teacherClassSubstitute": MessageLookupByLibrary.simpleMessage(
      "Substitute",
    ),
    "teacherClassSubstituteSection": MessageLookupByLibrary.simpleMessage(
      "Substitute teaching",
    ),
    "teacherClassSummaryTeachers": MessageLookupByLibrary.simpleMessage(
      "Teachers",
    ),
    "teacherClassTabAssignments": MessageLookupByLibrary.simpleMessage(
      "Assignments",
    ),
    "teacherClassTabGradebook": MessageLookupByLibrary.simpleMessage(
      "Gradebook",
    ),
    "teacherClassTabSessions": MessageLookupByLibrary.simpleMessage("Sessions"),
    "teacherClassTabSessionsShort": MessageLookupByLibrary.simpleMessage(
      "Sessions",
    ),
    "teacherClassTabStudents": MessageLookupByLibrary.simpleMessage("Students"),
    "teacherClassTabStudentsShort": MessageLookupByLibrary.simpleMessage(
      "Students",
    ),
    "teacherClassTeachersInClass": MessageLookupByLibrary.simpleMessage(
      "Teachers in class",
    ),
    "teacherClassTitle": MessageLookupByLibrary.simpleMessage("Class"),
    "teacherClassToday": MessageLookupByLibrary.simpleMessage("Today"),
    "teacherClassTodo": MessageLookupByLibrary.simpleMessage("To do"),
    "teacherClassToolsArchived": MessageLookupByLibrary.simpleMessage(
      "Class archived · View only",
    ),
    "teacherClassToolsAssignmentsSubtitle":
        MessageLookupByLibrary.simpleMessage(
          "Assignments, testcases and submissions",
        ),
    "teacherClassToolsGradebook": MessageLookupByLibrary.simpleMessage(
      "Gradebook and final results",
    ),
    "teacherClassToolsPermissionNote": MessageLookupByLibrary.simpleMessage(
      "Permissions follow your assignment.",
    ),
    "teacherClassToolsTitle": MessageLookupByLibrary.simpleMessage(
      "Class tools",
    ),
    "teacherClassTrack": MessageLookupByLibrary.simpleMessage("Tracking"),
    "teacherClassUpcoming": MessageLookupByLibrary.simpleMessage("Upcoming"),
    "teacherClassViewGradebook": MessageLookupByLibrary.simpleMessage(
      "View class gradebook",
    ),
    "teacherClassYou": m571,
    "teacherClassesAccessible": MessageLookupByLibrary.simpleMessage(
      "With access",
    ),
    "teacherClassesAssigned": MessageLookupByLibrary.simpleMessage("Assigned"),
    "teacherClassesClearFilters": MessageLookupByLibrary.simpleMessage(
      "Clear filters",
    ),
    "teacherClassesEmptyAccessible": m572,
    "teacherClassesEmptyAssigned": m573,
    "teacherClassesEmptyAssignedTitle": MessageLookupByLibrary.simpleMessage(
      "No classes assigned",
    ),
    "teacherClassesEmptyNewText": MessageLookupByLibrary.simpleMessage(
      "Create a personal class to teach on your own, or wait for your workplace to assign you.",
    ),
    "teacherClassesEmptyNewTitle": MessageLookupByLibrary.simpleMessage(
      "No classes yet",
    ),
    "teacherClassesEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Classes will appear here",
    ),
    "teacherClassesFilterActive": MessageLookupByLibrary.simpleMessage(
      "Teaching",
    ),
    "teacherClassesFilterArchived": MessageLookupByLibrary.simpleMessage(
      "Archived",
    ),
    "teacherClassesFilterDraft": MessageLookupByLibrary.simpleMessage("Draft"),
    "teacherClassesNotFoundMessage": MessageLookupByLibrary.simpleMessage(
      "Try another keyword or clear filters to see more classes.",
    ),
    "teacherClassesNotFoundTitle": MessageLookupByLibrary.simpleMessage(
      "No classes found",
    ),
    "teacherClassesSearch": MessageLookupByLibrary.simpleMessage(
      "Search classes",
    ),
    "teacherClassesTitle": MessageLookupByLibrary.simpleMessage("Classes"),
    "teacherContactAllClasses": MessageLookupByLibrary.simpleMessage(
      "All classes",
    ),
    "teacherContactBlocked": MessageLookupByLibrary.simpleMessage("Blocked"),
    "teacherContactByClass": MessageLookupByLibrary.simpleMessage("By class"),
    "teacherContactByCourse": MessageLookupByLibrary.simpleMessage(
      "Personal courses",
    ),
    "teacherContactChooseClass": MessageLookupByLibrary.simpleMessage(
      "Choose a class to find students.",
    ),
    "teacherContactClassLabel": MessageLookupByLibrary.simpleMessage(
      "Choose a class you teach",
    ),
    "teacherContactEmpty": MessageLookupByLibrary.simpleMessage(
      "No students to contact yet.",
    ),
    "teacherContactParentOf": m574,
    "teacherContactSearch": MessageLookupByLibrary.simpleMessage(
      "Student or parent name",
    ),
    "teacherContactTitle": MessageLookupByLibrary.simpleMessage(
      "Message a student",
    ),
    "teacherContentAddTitle": m575,
    "teacherContentArticle": MessageLookupByLibrary.simpleMessage("Article"),
    "teacherContentArticleHelper": MessageLookupByLibrary.simpleMessage(
      "HTML supported; e.g. <h2>Title</h2><p>Content</p>",
    ),
    "teacherContentArticleHint": MessageLookupByLibrary.simpleMessage(
      "Text with images and code",
    ),
    "teacherContentArticleMax": MessageLookupByLibrary.simpleMessage(
      "Up to 200,000 characters",
    ),
    "teacherContentArticleRequired": MessageLookupByLibrary.simpleMessage(
      "Enter the article content",
    ),
    "teacherContentAttachNote": MessageLookupByLibrary.simpleMessage(
      "Content is attached to the lesson only when you tap Save.",
    ),
    "teacherContentAuthorNew": MessageLookupByLibrary.simpleMessage(
      "Create new content",
    ),
    "teacherContentClosePreview": MessageLookupByLibrary.simpleMessage(
      "Close preview",
    ),
    "teacherContentDurationError": MessageLookupByLibrary.simpleMessage(
      "Enter a non-negative number of seconds",
    ),
    "teacherContentEditSelected": MessageLookupByLibrary.simpleMessage(
      "Edit selected content",
    ),
    "teacherContentEditTitle": m576,
    "teacherContentExercise": MessageLookupByLibrary.simpleMessage(
      "Coding exercise",
    ),
    "teacherContentExerciseHint": MessageLookupByLibrary.simpleMessage(
      "Coding or written task",
    ),
    "teacherContentFieldArticle": MessageLookupByLibrary.simpleMessage(
      "Article content (HTML)",
    ),
    "teacherContentFieldDuration": MessageLookupByLibrary.simpleMessage(
      "Duration (seconds)",
    ),
    "teacherContentFieldMandatory": MessageLookupByLibrary.simpleMessage(
      "Required content",
    ),
    "teacherContentFieldSubtitle": MessageLookupByLibrary.simpleMessage(
      "VTT subtitle URL (optional)",
    ),
    "teacherContentFieldTitle": MessageLookupByLibrary.simpleMessage(
      "Content title",
    ),
    "teacherContentFieldVideoUrl": MessageLookupByLibrary.simpleMessage(
      "Uploaded video URL",
    ),
    "teacherContentLivestream": MessageLookupByLibrary.simpleMessage(
      "Livestream",
    ),
    "teacherContentLivestreamHint": MessageLookupByLibrary.simpleMessage(
      "Live class",
    ),
    "teacherContentLivestreamNote": MessageLookupByLibrary.simpleMessage(
      "Livestream content is created in the curriculum. Class links and schedules are managed under classes; saving this content doesn\'t create a session.",
    ),
    "teacherContentPickLibrary": MessageLookupByLibrary.simpleMessage(
      "Choose from library",
    ),
    "teacherContentPreviewArticle": MessageLookupByLibrary.simpleMessage(
      "Preview article",
    ),
    "teacherContentQuiz": MessageLookupByLibrary.simpleMessage("Quiz"),
    "teacherContentQuizHint": MessageLookupByLibrary.simpleMessage(
      "Multiple-choice questions",
    ),
    "teacherContentResourceNone": MessageLookupByLibrary.simpleMessage(
      "No content selected",
    ),
    "teacherContentResourceRequired": MessageLookupByLibrary.simpleMessage(
      "Choose content before saving",
    ),
    "teacherContentResourceSelected": MessageLookupByLibrary.simpleMessage(
      "Linked content selected",
    ),
    "teacherContentSubtitleHelper": MessageLookupByLibrary.simpleMessage(
      "Leave empty to remove subtitles",
    ),
    "teacherContentUploadVideo": MessageLookupByLibrary.simpleMessage(
      "Upload video from device",
    ),
    "teacherContentVideo": MessageLookupByLibrary.simpleMessage("Video"),
    "teacherContentVideoHint": MessageLookupByLibrary.simpleMessage(
      "Upload a video or paste a link",
    ),
    "teacherContentVideoUrlHelper": MessageLookupByLibrary.simpleMessage(
      "Use a URL owned by your account. The server checks ownership.",
    ),
    "teacherContestCapacityLabel": MessageLookupByLibrary.simpleMessage(
      "Max participants (0: unlimited)",
    ),
    "teacherContestCapacityRange": MessageLookupByLibrary.simpleMessage(
      "0 to 100,000",
    ),
    "teacherContestDeleteDraft": MessageLookupByLibrary.simpleMessage(
      "Delete draft",
    ),
    "teacherContestDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "This contest will be deleted.",
    ),
    "teacherContestDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Delete draft?",
    ),
    "teacherContestDescriptionLabel": MessageLookupByLibrary.simpleMessage(
      "Description",
    ),
    "teacherContestDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Contest details",
    ),
    "teacherContestDurationLabel": MessageLookupByLibrary.simpleMessage(
      "Duration (minutes)",
    ),
    "teacherContestDurationRange": MessageLookupByLibrary.simpleMessage(
      "1 to 600 minutes",
    ),
    "teacherContestEditTitle": MessageLookupByLibrary.simpleMessage(
      "Edit contest",
    ),
    "teacherContestEditorTimeInvalid": MessageLookupByLibrary.simpleMessage(
      "Choose a question set and a time window long enough for the duration.",
    ),
    "teacherContestEnd": m577,
    "teacherContestNameLabel": MessageLookupByLibrary.simpleMessage(
      "Contest name",
    ),
    "teacherContestNoParticipants": MessageLookupByLibrary.simpleMessage(
      "No participants yet.",
    ),
    "teacherContestNoScore": MessageLookupByLibrary.simpleMessage(
      "No score yet",
    ),
    "teacherContestParticipants": MessageLookupByLibrary.simpleMessage(
      "Participants",
    ),
    "teacherContestPhaseActive": MessageLookupByLibrary.simpleMessage(
      "In progress",
    ),
    "teacherContestPhaseEnded": MessageLookupByLibrary.simpleMessage("Ended"),
    "teacherContestPhaseFinalized": MessageLookupByLibrary.simpleMessage(
      "Finalized",
    ),
    "teacherContestPhaseUpcoming": MessageLookupByLibrary.simpleMessage(
      "Upcoming",
    ),
    "teacherContestPublic": MessageLookupByLibrary.simpleMessage(
      "Show publicly",
    ),
    "teacherContestQuestionsDuration": m578,
    "teacherContestQuizLabel": MessageLookupByLibrary.simpleMessage(
      "Your question set",
    ),
    "teacherContestQuizOption": m579,
    "teacherContestRejectReason": m580,
    "teacherContestSaveDraft": MessageLookupByLibrary.simpleMessage(
      "Save draft",
    ),
    "teacherContestScore": m581,
    "teacherContestStart": m582,
    "teacherContestStatusCancelled": MessageLookupByLibrary.simpleMessage(
      "Cancelled",
    ),
    "teacherContestStatusDraft": MessageLookupByLibrary.simpleMessage("Draft"),
    "teacherContestStatusPendingReview": MessageLookupByLibrary.simpleMessage(
      "Under review",
    ),
    "teacherContestStatusPublished": MessageLookupByLibrary.simpleMessage(
      "Published",
    ),
    "teacherContestStatusRejected": MessageLookupByLibrary.simpleMessage(
      "Needs changes",
    ),
    "teacherContestSubmit": MessageLookupByLibrary.simpleMessage(
      "Submit for review",
    ),
    "teacherContestSubmitMessage": MessageLookupByLibrary.simpleMessage(
      "After submitting, the content will be locked during review.",
    ),
    "teacherContestSubmitTitle": MessageLookupByLibrary.simpleMessage(
      "Submit contest for review?",
    ),
    "teacherContestsCreate": MessageLookupByLibrary.simpleMessage(
      "Create contest",
    ),
    "teacherContestsEmpty": MessageLookupByLibrary.simpleMessage(
      "No contests yet. Create one from your question sets.",
    ),
    "teacherContestsSubtitle": m583,
    "teacherConversationAttachment": MessageLookupByLibrary.simpleMessage(
      "[Attachment]",
    ),
    "teacherConversationBlocked": MessageLookupByLibrary.simpleMessage(
      "This conversation is blocked. Messages can\'t be sent.",
    ),
    "teacherConversationHint": MessageLookupByLibrary.simpleMessage(
      "Write a message…",
    ),
    "teacherConversationNewer": MessageLookupByLibrary.simpleMessage("Newer"),
    "teacherConversationOffline": MessageLookupByLibrary.simpleMessage(
      "Not connected live. You can reload messages.",
    ),
    "teacherConversationOlder": MessageLookupByLibrary.simpleMessage("Older"),
    "teacherCourseAverage": MessageLookupByLibrary.simpleMessage("Average"),
    "teacherCourseCompleted": MessageLookupByLibrary.simpleMessage("Completed"),
    "teacherCourseContinueEditing": MessageLookupByLibrary.simpleMessage(
      "Continue editing",
    ),
    "teacherCourseCreateTitle": MessageLookupByLibrary.simpleMessage(
      "Create personal course",
    ),
    "teacherCourseDeliveryModeHint": MessageLookupByLibrary.simpleMessage(
      "Only class-based courses can have classes. Self-paced: students start right after buying.",
    ),
    "teacherCourseDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Manage personal course",
    ),
    "teacherCourseDiscountEndHelper": MessageLookupByLibrary.simpleMessage(
      "Uses device time. The end date is removed when the discount is removed.",
    ),
    "teacherCourseDiscountInvalid": MessageLookupByLibrary.simpleMessage(
      "The discount price must be greater than 0 and less than the original price",
    ),
    "teacherCourseDiscountPriceHelper": MessageLookupByLibrary.simpleMessage(
      "Leave empty to remove the current discount",
    ),
    "teacherCourseEditTitle": MessageLookupByLibrary.simpleMessage(
      "Edit course details",
    ),
    "teacherCourseEmptyLessons": m584,
    "teacherCourseEnrolledSubtitle": MessageLookupByLibrary.simpleMessage(
      "Track students and learning progress",
    ),
    "teacherCourseEnrolledTitle": MessageLookupByLibrary.simpleMessage(
      "Enrolled students",
    ),
    "teacherCourseExerciseStatement": MessageLookupByLibrary.simpleMessage(
      "Statement",
    ),
    "teacherCourseFieldAudience": MessageLookupByLibrary.simpleMessage(
      "Target audience",
    ),
    "teacherCourseFieldCategory": MessageLookupByLibrary.simpleMessage(
      "Category (optional)",
    ),
    "teacherCourseFieldDeliveryMode": MessageLookupByLibrary.simpleMessage(
      "Delivery mode",
    ),
    "teacherCourseFieldDescription": MessageLookupByLibrary.simpleMessage(
      "Full description",
    ),
    "teacherCourseFieldDiscountEnd": MessageLookupByLibrary.simpleMessage(
      "Discount ends (optional)",
    ),
    "teacherCourseFieldDiscountPrice": MessageLookupByLibrary.simpleMessage(
      "Discount price (optional)",
    ),
    "teacherCourseFieldFree": MessageLookupByLibrary.simpleMessage(
      "Free course",
    ),
    "teacherCourseFieldLanguage": MessageLookupByLibrary.simpleMessage(
      "Language",
    ),
    "teacherCourseFieldLevel": MessageLookupByLibrary.simpleMessage("Level"),
    "teacherCourseFieldMinVideo": MessageLookupByLibrary.simpleMessage(
      "Minimum video watch rate (%)",
    ),
    "teacherCourseFieldObjectives": MessageLookupByLibrary.simpleMessage(
      "Objectives",
    ),
    "teacherCourseFieldPreviewVideo": MessageLookupByLibrary.simpleMessage(
      "Intro video URL",
    ),
    "teacherCourseFieldPrice": MessageLookupByLibrary.simpleMessage(
      "Original price (VND)",
    ),
    "teacherCourseFieldRequirements": MessageLookupByLibrary.simpleMessage(
      "Requirements",
    ),
    "teacherCourseFieldSequential": MessageLookupByLibrary.simpleMessage(
      "Learn in order",
    ),
    "teacherCourseFieldShortDescription": MessageLookupByLibrary.simpleMessage(
      "Short description",
    ),
    "teacherCourseFieldThumbnail": MessageLookupByLibrary.simpleMessage(
      "Cover image URL",
    ),
    "teacherCourseFieldTitle": MessageLookupByLibrary.simpleMessage(
      "Course name",
    ),
    "teacherCourseHighest": MessageLookupByLibrary.simpleMessage("Highest"),
    "teacherCourseInfoAndPrice": MessageLookupByLibrary.simpleMessage(
      "Details and price",
    ),
    "teacherCourseInfoWritable": MessageLookupByLibrary.simpleMessage(
      "Course name, objectives, cover image and fee",
    ),
    "teacherCourseLanguageLength": MessageLookupByLibrary.simpleMessage(
      "Language code must be 1 to 10 characters",
    ),
    "teacherCourseLearning": MessageLookupByLibrary.simpleMessage("Learning"),
    "teacherCourseLessonCount": m585,
    "teacherCourseLevelAdvanced": MessageLookupByLibrary.simpleMessage(
      "Advanced",
    ),
    "teacherCourseLevelAll": MessageLookupByLibrary.simpleMessage("All levels"),
    "teacherCourseLevelBeginner": MessageLookupByLibrary.simpleMessage(
      "Beginner",
    ),
    "teacherCourseLevelIntermediate": MessageLookupByLibrary.simpleMessage(
      "Intermediate",
    ),
    "teacherCourseManage": MessageLookupByLibrary.simpleMessage(
      "Manage course",
    ),
    "teacherCourseMembersSearch": MessageLookupByLibrary.simpleMessage(
      "Find learner",
    ),
    "teacherCourseMinVideoRange": MessageLookupByLibrary.simpleMessage(
      "Enter a number from 1 to 100",
    ),
    "teacherCourseNeedLesson": MessageLookupByLibrary.simpleMessage(
      "Add at least one lesson before submitting for review.",
    ),
    "teacherCourseOnePerLine": MessageLookupByLibrary.simpleMessage(
      "One item per line",
    ),
    "teacherCourseOpenOutline": MessageLookupByLibrary.simpleMessage(
      "Open curriculum",
    ),
    "teacherCourseOutline": MessageLookupByLibrary.simpleMessage("Curriculum"),
    "teacherCourseOutlineNotReady": MessageLookupByLibrary.simpleMessage(
      "Curriculum not ready",
    ),
    "teacherCourseOutlineReadOnly": MessageLookupByLibrary.simpleMessage(
      "View existing chapters, lessons and content.",
    ),
    "teacherCourseOutlineWritable": MessageLookupByLibrary.simpleMessage(
      "Build each chapter, lesson and material for your course.",
    ),
    "teacherCourseParticipants": MessageLookupByLibrary.simpleMessage(
      "Participants",
    ),
    "teacherCoursePickDateTime": MessageLookupByLibrary.simpleMessage(
      "Choose date and time",
    ),
    "teacherCoursePriceInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a valid, non-negative amount",
    ),
    "teacherCourseQuizAttempts": MessageLookupByLibrary.simpleMessage(
      "Attempts",
    ),
    "teacherCourseQuizPass": MessageLookupByLibrary.simpleMessage(
      "Passing score",
    ),
    "teacherCourseQuizTime": MessageLookupByLibrary.simpleMessage("Time"),
    "teacherCourseRatingFilter": MessageLookupByLibrary.simpleMessage("Rating"),
    "teacherCourseReadOnlyByStatus": MessageLookupByLibrary.simpleMessage(
      "Read-only due to the course\'s current status",
    ),
    "teacherCourseResults": MessageLookupByLibrary.simpleMessage(
      "Results & ranking",
    ),
    "teacherCourseResultsEmpty": MessageLookupByLibrary.simpleMessage(
      "No submissions yet",
    ),
    "teacherCourseResultsHint": MessageLookupByLibrary.simpleMessage(
      "Ranking updates as submissions arrive, including during the contest.",
    ),
    "teacherCourseReviewCount": MessageLookupByLibrary.simpleMessage("Reviews"),
    "teacherCourseReviewEmpty": MessageLookupByLibrary.simpleMessage(
      "No reviews yet",
    ),
    "teacherCourseReviews": MessageLookupByLibrary.simpleMessage("Reviews"),
    "teacherCourseSaveNote": MessageLookupByLibrary.simpleMessage(
      "Saving details doesn\'t submit for review. You can build the curriculum, then submit from the course management page.",
    ),
    "teacherCourseSectionContent": MessageLookupByLibrary.simpleMessage(
      "Content",
    ),
    "teacherCourseSectionLearning": MessageLookupByLibrary.simpleMessage(
      "Learning mode",
    ),
    "teacherCourseSectionMedia": MessageLookupByLibrary.simpleMessage(
      "Images and introduction",
    ),
    "teacherCourseSectionPrice": MessageLookupByLibrary.simpleMessage("Price"),
    "teacherCourseSequentialHint": MessageLookupByLibrary.simpleMessage(
      "Students finish a lesson before the next one unlocks.",
    ),
    "teacherCourseSettings": MessageLookupByLibrary.simpleMessage("Settings"),
    "teacherCourseStatusArchived": MessageLookupByLibrary.simpleMessage(
      "Archived",
    ),
    "teacherCourseStatusDraft": MessageLookupByLibrary.simpleMessage("Draft"),
    "teacherCourseStatusPendingReview": MessageLookupByLibrary.simpleMessage(
      "Pending review",
    ),
    "teacherCourseStatusPublished": MessageLookupByLibrary.simpleMessage(
      "Published",
    ),
    "teacherCourseStatusRejected": MessageLookupByLibrary.simpleMessage(
      "Rejected",
    ),
    "teacherCourseStudentCount": m586,
    "teacherCourseSubmitBody": MessageLookupByLibrary.simpleMessage(
      "The curriculum has content. It will be checked again before acceptance. You can\'t edit while it\'s pending review.",
    ),
    "teacherCourseSubmitTitle": MessageLookupByLibrary.simpleMessage(
      "Submit course for review?",
    ),
    "teacherCourseTagPick": MessageLookupByLibrary.simpleMessage(
      "Choose course tags",
    ),
    "teacherCourseTitleLength": MessageLookupByLibrary.simpleMessage(
      "Name must be 2 to 255 characters",
    ),
    "teacherCourseUnanswered": MessageLookupByLibrary.simpleMessage(
      "Unanswered",
    ),
    "teacherCourseUrlInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a valid http/https URL",
    ),
    "teacherCourseWithdrawBody": MessageLookupByLibrary.simpleMessage(
      "The course returns to draft so you can keep editing.",
    ),
    "teacherCourseWithdrawTitle": MessageLookupByLibrary.simpleMessage(
      "Withdraw review request?",
    ),
    "teacherCoursesClearFilters": MessageLookupByLibrary.simpleMessage(
      "Clear filters",
    ),
    "teacherCoursesCreate": MessageLookupByLibrary.simpleMessage(
      "Create course",
    ),
    "teacherCoursesCreateFirst": MessageLookupByLibrary.simpleMessage(
      "Create your first course",
    ),
    "teacherCoursesEarningsSubtitle": MessageLookupByLibrary.simpleMessage(
      "Course revenue and payout account",
    ),
    "teacherCoursesEarningsTitle": MessageLookupByLibrary.simpleMessage(
      "Personal earnings",
    ),
    "teacherCoursesEditOnWeb": MessageLookupByLibrary.simpleMessage(
      "Create and edit courses on the web.",
    ),
    "teacherCoursesEmptyFilteredMessage": MessageLookupByLibrary.simpleMessage(
      "Try another keyword or clear the filters to see other courses.",
    ),
    "teacherCoursesEmptyFilteredTitle": MessageLookupByLibrary.simpleMessage(
      "No courses match the filters",
    ),
    "teacherCoursesEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Start with a topic you want to share. Courses always belong to your personal account, even when you work for an organization.",
    ),
    "teacherCoursesEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Your first course",
    ),
    "teacherCoursesManageMenu": MessageLookupByLibrary.simpleMessage(
      "Teaching management",
    ),
    "teacherCoursesMyContests": MessageLookupByLibrary.simpleMessage(
      "My contests",
    ),
    "teacherCoursesPageSummary": m587,
    "teacherCoursesSearchLabel": MessageLookupByLibrary.simpleMessage(
      "Search my courses",
    ),
    "teacherCoursesTagline": MessageLookupByLibrary.simpleMessage(
      "Share your knowledge, your way.",
    ),
    "teacherCoursesTitle": MessageLookupByLibrary.simpleMessage(
      "Personal courses",
    ),
    "teacherCoursesTotalPersonal": m588,
    "teacherCoursesVideoUploads": MessageLookupByLibrary.simpleMessage(
      "Video uploads",
    ),
    "teacherCreateShort": MessageLookupByLibrary.simpleMessage("Create"),
    "teacherDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "teacherDeleteFailed": m589,
    "teacherDifficultyEasy": MessageLookupByLibrary.simpleMessage("Easy"),
    "teacherDifficultyHard": MessageLookupByLibrary.simpleMessage("Hard"),
    "teacherDifficultyMedium": MessageLookupByLibrary.simpleMessage("Medium"),
    "teacherDiscardChanges": MessageLookupByLibrary.simpleMessage(
      "Discard changes",
    ),
    "teacherDiscardChangesPrompt": MessageLookupByLibrary.simpleMessage(
      "Discard changes and go back?",
    ),
    "teacherDiscussionAsk": MessageLookupByLibrary.simpleMessage(
      "Ask a question",
    ),
    "teacherDiscussionContentLabel": MessageLookupByLibrary.simpleMessage(
      "Content",
    ),
    "teacherDiscussionCreateTitle": MessageLookupByLibrary.simpleMessage(
      "Create discussion",
    ),
    "teacherDiscussionDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Discussion details",
    ),
    "teacherDiscussionEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Ask questions and share learning tips with the community.",
    ),
    "teacherDiscussionEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Discuss lessons together",
    ),
    "teacherDiscussionInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a title of at least 3 characters and some content.",
    ),
    "teacherDiscussionPost": MessageLookupByLibrary.simpleMessage("Post"),
    "teacherDiscussionPosting": MessageLookupByLibrary.simpleMessage(
      "Posting…",
    ),
    "teacherDiscussionReplies": m590,
    "teacherDiscussionRepliesSection": MessageLookupByLibrary.simpleMessage(
      "Replies",
    ),
    "teacherDiscussionReplyLabel": MessageLookupByLibrary.simpleMessage(
      "Write a reply",
    ),
    "teacherDiscussionSendReply": MessageLookupByLibrary.simpleMessage(
      "Send reply",
    ),
    "teacherDiscussionTitleLabel": MessageLookupByLibrary.simpleMessage(
      "Title",
    ),
    "teacherDrawerAbsence": MessageLookupByLibrary.simpleMessage(
      "Absence requests",
    ),
    "teacherDrawerAssignments": MessageLookupByLibrary.simpleMessage(
      "Assignments",
    ),
    "teacherDrawerContests": MessageLookupByLibrary.simpleMessage("Contests"),
    "teacherDrawerLive": MessageLookupByLibrary.simpleMessage("Online classes"),
    "teacherDrawerManageStudents": MessageLookupByLibrary.simpleMessage(
      "Manage students",
    ),
    "teacherDrawerReports": MessageLookupByLibrary.simpleMessage("Reports"),
    "teacherDrawerRole": m591,
    "teacherDrawerStats": MessageLookupByLibrary.simpleMessage("Statistics"),
    "teacherDrawerStudents": MessageLookupByLibrary.simpleMessage("Students"),
    "teacherDrawerTeaching": MessageLookupByLibrary.simpleMessage("Teaching"),
    "teacherEarningsAll": MessageLookupByLibrary.simpleMessage("All"),
    "teacherEarningsHistory": MessageLookupByLibrary.simpleMessage(
      "Transaction history",
    ),
    "teacherEarningsHistorySubtitle": MessageLookupByLibrary.simpleMessage(
      "Track revenue and payouts",
    ),
    "teacherEarningsIntro": MessageLookupByLibrary.simpleMessage(
      "Your course revenue, always in your personal account.",
    ),
    "teacherEarningsMinShort": m592,
    "teacherEarningsMinWithdrawal": m593,
    "teacherEarningsOpenRequest": MessageLookupByLibrary.simpleMessage(
      "Request in progress",
    ),
    "teacherEarningsOverview": MessageLookupByLibrary.simpleMessage(
      "Earnings overview",
    ),
    "teacherEarningsPaidOut": MessageLookupByLibrary.simpleMessage("paid out"),
    "teacherEarningsPayoutAccount": MessageLookupByLibrary.simpleMessage(
      "Payout account",
    ),
    "teacherEarningsRecent": MessageLookupByLibrary.simpleMessage(
      "Recent transactions",
    ),
    "teacherEarningsRefresh": MessageLookupByLibrary.simpleMessage(
      "Refresh balance",
    ),
    "teacherEarningsSending": MessageLookupByLibrary.simpleMessage("Sending…"),
    "teacherEarningsSentOn": m594,
    "teacherEarningsTitle": MessageLookupByLibrary.simpleMessage(
      "Personal earnings",
    ),
    "teacherEarningsTotalIn": MessageLookupByLibrary.simpleMessage(
      "total earned",
    ),
    "teacherEarningsWithdraw": MessageLookupByLibrary.simpleMessage("Withdraw"),
    "teacherEarningsWithdrawRow": m595,
    "teacherEarningsWithdrawSubtitle": MessageLookupByLibrary.simpleMessage(
      "Request status and history",
    ),
    "teacherEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "teacherEditOnWeb": MessageLookupByLibrary.simpleMessage("Edit on web"),
    "teacherEditOnWebCodingContest": MessageLookupByLibrary.simpleMessage(
      "Coding contests need their problems and test cases edited on the 40Study website (Teacher → Contests). The app can only edit multiple-choice contests.",
    ),
    "teacherEnrollmentsEmpty": MessageLookupByLibrary.simpleMessage(
      "No students have enrolled in this course yet.",
    ),
    "teacherEnrollmentsPageSummary": m596,
    "teacherEnrollmentsSubtitle": m597,
    "teacherEnrollmentsTitle": MessageLookupByLibrary.simpleMessage(
      "Course students",
    ),
    "teacherErrorChunkUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "The storage server hasn\'t confirmed this part of the video. You can resume this session.",
    ),
    "teacherErrorClassArchived": MessageLookupByLibrary.simpleMessage(
      "This class is archived and read-only. Reopen the class to make changes.",
    ),
    "teacherErrorConflict": MessageLookupByLibrary.simpleMessage(
      "The status has changed. Reload the data before continuing.",
    ),
    "teacherErrorForbidden": MessageLookupByLibrary.simpleMessage(
      "You don\'t have permission to do this.",
    ),
    "teacherErrorGeneric": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t complete the action. Please try again.",
    ),
    "teacherErrorLiveStateConflict": MessageLookupByLibrary.simpleMessage(
      "The live session has already started or ended. Reload to see its latest status.",
    ),
    "teacherErrorNoNewSession": MessageLookupByLibrary.simpleMessage(
      "No new session was received. Please sign in again.",
    ),
    "teacherErrorNotFound": MessageLookupByLibrary.simpleMessage(
      "This content is no longer available or you don\'t have access.",
    ),
    "teacherErrorPlatformFeeExpired": MessageLookupByLibrary.simpleMessage(
      "Your platform fee has expired, so the account is temporarily locked. Please renew the platform fee on the web to continue.",
    ),
    "teacherErrorRateLimited": MessageLookupByLibrary.simpleMessage(
      "Too many requests, try again shortly",
    ),
    "teacherErrorServerUnavailable": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t connect to the server. Please try again.",
    ),
    "teacherErrorSessionExpired": MessageLookupByLibrary.simpleMessage(
      "Your session has expired. Please sign in again.",
    ),
    "teacherErrorStorageUrlInvalid": MessageLookupByLibrary.simpleMessage(
      "Invalid storage address.",
    ),
    "teacherErrorTimeout": MessageLookupByLibrary.simpleMessage(
      "The connection timed out. Check saved data before trying again.",
    ),
    "teacherErrorUploadSessionInvalid": MessageLookupByLibrary.simpleMessage(
      "Invalid video upload session.",
    ),
    "teacherErrorValidation": MessageLookupByLibrary.simpleMessage(
      "Some information is invalid. Please check and try again.",
    ),
    "teacherErrorValidationField": m9,
    "teacherErrorVideoMismatch": MessageLookupByLibrary.simpleMessage(
      "Select the exact original video again (name and size must match).",
    ),
    "teacherErrorWorkplaceInactiveMember": MessageLookupByLibrary.simpleMessage(
      "You\'re no longer an active member of the selected workplace. Choose a workplace again or sign in again.",
    ),
    "teacherErrorWorkplaceUnavailable": MessageLookupByLibrary.simpleMessage(
      "This workplace is no longer available.",
    ),
    "teacherEvalAvg": MessageLookupByLibrary.simpleMessage("avg score"),
    "teacherEvalHighRisk": MessageLookupByLibrary.simpleMessage("high risk"),
    "teacherEvalImprove": MessageLookupByLibrary.simpleMessage("To improve"),
    "teacherEvalIntro": MessageLookupByLibrary.simpleMessage(
      "Scores each student\'s focus and engagement and alerts parents on risk.",
    ),
    "teacherEvalNone": MessageLookupByLibrary.simpleMessage(
      "No student stayed long enough to review.",
    ),
    "teacherEvalNotEnded": MessageLookupByLibrary.simpleMessage(
      "The session hasn\'t ended yet",
    ),
    "teacherEvalNotified": MessageLookupByLibrary.simpleMessage(
      "parents alerted",
    ),
    "teacherEvalParentsNotified": m598,
    "teacherEvalRiskHigh": MessageLookupByLibrary.simpleMessage("High risk"),
    "teacherEvalRiskLow": MessageLookupByLibrary.simpleMessage("Low"),
    "teacherEvalRiskMedium": MessageLookupByLibrary.simpleMessage("Medium"),
    "teacherEvalRun": MessageLookupByLibrary.simpleMessage("Review session"),
    "teacherEvalRunning": MessageLookupByLibrary.simpleMessage(
      "Reviewing students…",
    ),
    "teacherEvalRunningHint": MessageLookupByLibrary.simpleMessage(
      "This can take a minute.",
    ),
    "teacherEvalScore": m599,
    "teacherEvalSeeAll": m600,
    "teacherEvalStrengths": MessageLookupByLibrary.simpleMessage("Strengths"),
    "teacherEvalStudents": MessageLookupByLibrary.simpleMessage("Students"),
    "teacherEvalTitle": MessageLookupByLibrary.simpleMessage("AI review"),
    "teacherExerciseCreate": MessageLookupByLibrary.simpleMessage(
      "Create coding exercise",
    ),
    "teacherExerciseDeleteTestcaseBody": MessageLookupByLibrary.simpleMessage(
      "The test case will be permanently deleted.",
    ),
    "teacherExerciseDeleteTestcaseTitle": MessageLookupByLibrary.simpleMessage(
      "Delete test case?",
    ),
    "teacherExerciseDeleteTestcaseTooltip": m601,
    "teacherExerciseEditSettings": MessageLookupByLibrary.simpleMessage(
      "Edit problem and settings",
    ),
    "teacherExerciseFieldDescription": MessageLookupByLibrary.simpleMessage(
      "Problem description",
    ),
    "teacherExerciseFieldDifficulty": MessageLookupByLibrary.simpleMessage(
      "Difficulty",
    ),
    "teacherExerciseFieldLanguages": MessageLookupByLibrary.simpleMessage(
      "Programming languages",
    ),
    "teacherExerciseFieldMemory": MessageLookupByLibrary.simpleMessage(
      "Memory limit (MB)",
    ),
    "teacherExerciseFieldPass": MessageLookupByLibrary.simpleMessage(
      "Test cases required to pass (%)",
    ),
    "teacherExerciseFieldStarter": MessageLookupByLibrary.simpleMessage(
      "Starter code",
    ),
    "teacherExerciseFieldTimeLimit": MessageLookupByLibrary.simpleMessage(
      "Time limit per test case (seconds)",
    ),
    "teacherExerciseFieldTitle": MessageLookupByLibrary.simpleMessage(
      "Problem name",
    ),
    "teacherExerciseIntro": MessageLookupByLibrary.simpleMessage(
      "Write the problem, then add sample and hidden test cases. The exercise is only attached to the lesson after you save the content on the previous screen.",
    ),
    "teacherExerciseLanguagesError": MessageLookupByLibrary.simpleMessage(
      "Enter at least one language code; no blanks between commas",
    ),
    "teacherExerciseLanguagesHelper": MessageLookupByLibrary.simpleMessage(
      "Comma-separated language codes: python, go, javascript",
    ),
    "teacherExerciseLimits": m602,
    "teacherExerciseManageDelete": MessageLookupByLibrary.simpleMessage(
      "Delete exercise",
    ),
    "teacherExerciseManageDeleteBody": MessageLookupByLibrary.simpleMessage(
      "Students won\'t be able to open this exercise in the lessons using it. Submissions are kept on the system.",
    ),
    "teacherExerciseManageDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t delete the exercise",
    ),
    "teacherExerciseManageDeleteHint": MessageLookupByLibrary.simpleMessage(
      "Students can no longer open it",
    ),
    "teacherExerciseManageDeleteTitle": m603,
    "teacherExerciseManageEditTest": m604,
    "teacherExerciseManageErrorOutput": MessageLookupByLibrary.simpleMessage(
      "Error message",
    ),
    "teacherExerciseManageLanguage": MessageLookupByLibrary.simpleMessage(
      "Language",
    ),
    "teacherExerciseManageMore": MessageLookupByLibrary.simpleMessage(
      "Exercise actions",
    ),
    "teacherExerciseManageNoSubmissions": MessageLookupByLibrary.simpleMessage(
      "No student has submitted this exercise yet.",
    ),
    "teacherExerciseManageRegradeNote": MessageLookupByLibrary.simpleMessage(
      "Editing a test regrades submitted work.",
    ),
    "teacherExerciseManageResult": MessageLookupByLibrary.simpleMessage(
      "Result",
    ),
    "teacherExerciseManageRun": MessageLookupByLibrary.simpleMessage("Run"),
    "teacherExerciseManageStudent": MessageLookupByLibrary.simpleMessage(
      "Student",
    ),
    "teacherExerciseManageSubmissionCount": m605,
    "teacherExerciseManageSubmissionTitle": m606,
    "teacherExerciseManageSubmissionsTab": MessageLookupByLibrary.simpleMessage(
      "Submissions",
    ),
    "teacherExerciseManageSubmittedAt": MessageLookupByLibrary.simpleMessage(
      "Submitted at",
    ),
    "teacherExerciseManageTests": m607,
    "teacherExerciseManageVerdictAccepted":
        MessageLookupByLibrary.simpleMessage("Accepted"),
    "teacherExerciseManageVerdictCompile": MessageLookupByLibrary.simpleMessage(
      "Compile error",
    ),
    "teacherExerciseManageVerdictMemory": MessageLookupByLibrary.simpleMessage(
      "Memory limit",
    ),
    "teacherExerciseManageVerdictOther": MessageLookupByLibrary.simpleMessage(
      "Unknown",
    ),
    "teacherExerciseManageVerdictPending": MessageLookupByLibrary.simpleMessage(
      "Grading",
    ),
    "teacherExerciseManageVerdictRuntime": MessageLookupByLibrary.simpleMessage(
      "Runtime error",
    ),
    "teacherExerciseManageVerdictSystem": MessageLookupByLibrary.simpleMessage(
      "Judge unavailable",
    ),
    "teacherExerciseManageVerdictTime": MessageLookupByLibrary.simpleMessage(
      "Time limit",
    ),
    "teacherExerciseManageVerdictWrong": MessageLookupByLibrary.simpleMessage(
      "Wrong answer",
    ),
    "teacherExerciseMemoryLimitRange": m10,
    "teacherExerciseNoTestcases": MessageLookupByLibrary.simpleMessage(
      "No test cases yet; the exercise can\'t be auto-graded.",
    ),
    "teacherExercisePick": MessageLookupByLibrary.simpleMessage(
      "Choose this exercise",
    ),
    "teacherExercisePositiveInt": MessageLookupByLibrary.simpleMessage(
      "Enter a whole number greater than 0",
    ),
    "teacherExerciseSettingsTitle": MessageLookupByLibrary.simpleMessage(
      "Coding problem",
    ),
    "teacherExerciseTestcaseTitle": m608,
    "teacherExerciseTimeLimitRange": m11,
    "teacherFieldCertificateInfo": MessageLookupByLibrary.simpleMessage(
      "Certificate information",
    ),
    "teacherFieldDepartment": MessageLookupByLibrary.simpleMessage(
      "Department",
    ),
    "teacherFieldDescription": MessageLookupByLibrary.simpleMessage(
      "Description",
    ),
    "teacherFieldEducationLevel": MessageLookupByLibrary.simpleMessage(
      "Education level",
    ),
    "teacherFieldExperienceYears": MessageLookupByLibrary.simpleMessage(
      "Years of experience",
    ),
    "teacherFieldInvalid": m609,
    "teacherFieldSpecialization": MessageLookupByLibrary.simpleMessage(
      "Specialization",
    ),
    "teacherFieldTitle": MessageLookupByLibrary.simpleMessage("Title"),
    "teacherFilterAll": MessageLookupByLibrary.simpleMessage("All"),
    "teacherFinalCalculate": MessageLookupByLibrary.simpleMessage(
      "Calculate results",
    ),
    "teacherFinalEditNote": MessageLookupByLibrary.simpleMessage(
      "Edit final comment",
    ),
    "teacherFinalEmpty": MessageLookupByLibrary.simpleMessage(
      "Final results not calculated yet.",
    ),
    "teacherFinalExplain": MessageLookupByLibrary.simpleMessage(
      "Calculate: takes each student\'s weighted average (10-point scale) of entered scores, then ranks and assigns letter grades. Students without any score are not included. Finalizing recalculates first.",
    ),
    "teacherFinalFinalize": MessageLookupByLibrary.simpleMessage(
      "Finalize results",
    ),
    "teacherFinalFinalizeConfirm": MessageLookupByLibrary.simpleMessage(
      "Finalize the whole class\'s results? Review each student before confirming.",
    ),
    "teacherFinalFinalizedAt": m610,
    "teacherFinalNeedColumns": MessageLookupByLibrary.simpleMessage(
      "The gradebook has no columns yet. Add columns and enter scores before calculating.",
    ),
    "teacherFinalNotFinalized": MessageLookupByLibrary.simpleMessage(
      "Not finalized",
    ),
    "teacherFinalNoteTitle": MessageLookupByLibrary.simpleMessage(
      "Final comment",
    ),
    "teacherFinalOverrideAverage": m611,
    "teacherFinalOverrideAvgShort": m612,
    "teacherFinalOverrideGpa": MessageLookupByLibrary.simpleMessage("GPA"),
    "teacherFinalOverrideGpaInvalid": MessageLookupByLibrary.simpleMessage(
      "GPA must be between 0 and 4",
    ),
    "teacherFinalOverrideGpaRange": MessageLookupByLibrary.simpleMessage(
      "From 0 to 4",
    ),
    "teacherFinalOverrideGpaShort": m613,
    "teacherFinalOverrideHintAuto": MessageLookupByLibrary.simpleMessage(
      "From the calculated score",
    ),
    "teacherFinalOverrideHintManual": m614,
    "teacherFinalOverrideInvalid": MessageLookupByLibrary.simpleMessage(
      "The letter grade must have 1–5 characters and the GPA must be between 0 and 4.",
    ),
    "teacherFinalOverrideLetter": MessageLookupByLibrary.simpleMessage(
      "Letter grade",
    ),
    "teacherFinalOverrideLocked": MessageLookupByLibrary.simpleMessage(
      "Grades are finalized and can no longer be edited.",
    ),
    "teacherFinalOverrideManual": MessageLookupByLibrary.simpleMessage(
      "edited manually",
    ),
    "teacherFinalOverrideNotes": MessageLookupByLibrary.simpleMessage("Notes"),
    "teacherFinalOverrideReset": MessageLookupByLibrary.simpleMessage(
      "Use the calculated grade",
    ),
    "teacherFinalRank": m615,
    "teacherFinalRecalculateConfirm": MessageLookupByLibrary.simpleMessage(
      "Recalculate final grades from saved grades?",
    ),
    "teacherFinalTitle": MessageLookupByLibrary.simpleMessage(
      "Class final results",
    ),
    "teacherFormDiscardBody": MessageLookupByLibrary.simpleMessage(
      "Unsaved content will be lost.",
    ),
    "teacherFormDiscardConfirm": MessageLookupByLibrary.simpleMessage(
      "Discard changes",
    ),
    "teacherFormDiscardTitle": MessageLookupByLibrary.simpleMessage(
      "Discard changes?",
    ),
    "teacherFormFieldRequired": m616,
    "teacherFormSaving": MessageLookupByLibrary.simpleMessage("Saving…"),
    "teacherFormUnsaved": MessageLookupByLibrary.simpleMessage(
      "You have unsaved changes",
    ),
    "teacherGotIt": MessageLookupByLibrary.simpleMessage("Got it"),
    "teacherGradeAddColumn": MessageLookupByLibrary.simpleMessage("Add column"),
    "teacherGradeAvg": MessageLookupByLibrary.simpleMessage("Avg"),
    "teacherGradeByColumn": MessageLookupByLibrary.simpleMessage("By column"),
    "teacherGradeByStudent": MessageLookupByLibrary.simpleMessage("By student"),
    "teacherGradeClassAvg": MessageLookupByLibrary.simpleMessage("class avg"),
    "teacherGradeColumnActions": m617,
    "teacherGradeColumnAdd": MessageLookupByLibrary.simpleMessage(
      "Add grade column",
    ),
    "teacherGradeColumnConfigEdit": MessageLookupByLibrary.simpleMessage(
      "Edit column configuration",
    ),
    "teacherGradeColumnDelete": MessageLookupByLibrary.simpleMessage(
      "Delete column configuration",
    ),
    "teacherGradeColumnDeleteConfirm": m618,
    "teacherGradeColumnEdit": MessageLookupByLibrary.simpleMessage(
      "Edit column",
    ),
    "teacherGradeColumnEditTitle": MessageLookupByLibrary.simpleMessage(
      "Edit grade column",
    ),
    "teacherGradeColumnForEntry": MessageLookupByLibrary.simpleMessage(
      "Grade column for new entries",
    ),
    "teacherGradeColumnMoveDown": MessageLookupByLibrary.simpleMessage(
      "Move down",
    ),
    "teacherGradeColumnMoveUp": MessageLookupByLibrary.simpleMessage("Move up"),
    "teacherGradeColumnNameInvalid": MessageLookupByLibrary.simpleMessage(
      "Column name must be 1–100 characters.",
    ),
    "teacherGradeColumnOption": m619,
    "teacherGradeColumnSub": m620,
    "teacherGradeColumnSubtitle": m621,
    "teacherGradeColumnUpdated": MessageLookupByLibrary.simpleMessage(
      "Grade column updated.",
    ),
    "teacherGradeColumnsEmpty": MessageLookupByLibrary.simpleMessage(
      "No grade columns yet. Add a column to get started.",
    ),
    "teacherGradeColumnsIntro": MessageLookupByLibrary.simpleMessage(
      "Set the name, max score and weight before entering grades. Changing the configuration doesn\'t modify saved grades.",
    ),
    "teacherGradeColumnsTitle": MessageLookupByLibrary.simpleMessage(
      "Grade columns",
    ),
    "teacherGradeDiscardDrafts": MessageLookupByLibrary.simpleMessage(
      "Discard unsaved grade drafts?",
    ),
    "teacherGradeEdit": MessageLookupByLibrary.simpleMessage("Edit grade"),
    "teacherGradeEntryEntered": MessageLookupByLibrary.simpleMessage("entered"),
    "teacherGradeEntryHint": MessageLookupByLibrary.simpleMessage(
      "Empty cells mean no grade yet. Existing grades are edited individually; final results use each saved grade\'s weight.",
    ),
    "teacherGradeEntryReadOnly": MessageLookupByLibrary.simpleMessage(
      "View only",
    ),
    "teacherGradeEntryScale": MessageLookupByLibrary.simpleMessage("Scale"),
    "teacherGradeEntryWeight": MessageLookupByLibrary.simpleMessage("Weight"),
    "teacherGradeFieldColumnName": MessageLookupByLibrary.simpleMessage(
      "Column name",
    ),
    "teacherGradeFieldFeedback": MessageLookupByLibrary.simpleMessage(
      "Feedback",
    ),
    "teacherGradeFieldMaxScore": MessageLookupByLibrary.simpleMessage(
      "Max score",
    ),
    "teacherGradeFieldScore": MessageLookupByLibrary.simpleMessage("Score"),
    "teacherGradeFieldType": MessageLookupByLibrary.simpleMessage("Grade type"),
    "teacherGradeFieldWeight": MessageLookupByLibrary.simpleMessage(
      "Weight (0–1)",
    ),
    "teacherGradeFinal": MessageLookupByLibrary.simpleMessage("Final results"),
    "teacherGradeFinalRow": MessageLookupByLibrary.simpleMessage(
      "Final grades",
    ),
    "teacherGradeFinalRowSub": MessageLookupByLibrary.simpleMessage(
      "Calculated from weights",
    ),
    "teacherGradeFinalizeAction": MessageLookupByLibrary.simpleMessage(
      "Calculate and finalize",
    ),
    "teacherGradeFinalizeConfirm": MessageLookupByLibrary.simpleMessage(
      "Calculate and finalize",
    ),
    "teacherGradeFinalizeIncomplete": m622,
    "teacherGradeFinalizeMessage": MessageLookupByLibrary.simpleMessage(
      "Final grades are recalculated from saved scores. You can still edit or recalculate them afterwards.",
    ),
    "teacherGradeFinalizeNeedColumns": MessageLookupByLibrary.simpleMessage(
      "Needs at least one grade column",
    ),
    "teacherGradeFinalizeTitle": MessageLookupByLibrary.simpleMessage(
      "Calculate and finalize final grades?",
    ),
    "teacherGradeFinalized": MessageLookupByLibrary.simpleMessage("Finalized"),
    "teacherGradeFinalizedDone": MessageLookupByLibrary.simpleMessage(
      "Final grades finalized",
    ),
    "teacherGradeGradedStudents": MessageLookupByLibrary.simpleMessage(
      "graded students",
    ),
    "teacherGradeIncomplete": MessageLookupByLibrary.simpleMessage(
      "columns incomplete",
    ),
    "teacherGradeInputHelper": MessageLookupByLibrary.simpleMessage(
      "Leave empty if not graded",
    ),
    "teacherGradeInputLabel": m623,
    "teacherGradeItemSubtitle": m624,
    "teacherGradeLeaveTitle": MessageLookupByLibrary.simpleMessage(
      "Grades not saved",
    ),
    "teacherGradeLeftClass": MessageLookupByLibrary.simpleMessage("Left class"),
    "teacherGradeLockedAt": m625,
    "teacherGradeLockedError": MessageLookupByLibrary.simpleMessage(
      "Gradebook is finalized and can\'t be edited",
    ),
    "teacherGradeLockedHint": MessageLookupByLibrary.simpleMessage(
      "Grades and columns can\'t be edited.",
    ),
    "teacherGradeLockedTitle": MessageLookupByLibrary.simpleMessage(
      "Grades finalized",
    ),
    "teacherGradeManageColumns": MessageLookupByLibrary.simpleMessage(
      "Manage grade columns",
    ),
    "teacherGradeMax": m626,
    "teacherGradeMore": MessageLookupByLibrary.simpleMessage("More"),
    "teacherGradeNoColumns": MessageLookupByLibrary.simpleMessage(
      "No grade columns yet",
    ),
    "teacherGradeNotEntered": MessageLookupByLibrary.simpleMessage(
      "Not entered",
    ),
    "teacherGradePartialSave": MessageLookupByLibrary.simpleMessage(
      "New scores were saved but some edits failed. The gradebook was reloaded and remaining drafts kept; save again.",
    ),
    "teacherGradeSave": MessageLookupByLibrary.simpleMessage("Save grades"),
    "teacherGradeSaveErrors": m627,
    "teacherGradeSaveNew": m628,
    "teacherGradeSaved": MessageLookupByLibrary.simpleMessage("Grades saved"),
    "teacherGradeSavedCount": m629,
    "teacherGradeScaleInvalid": MessageLookupByLibrary.simpleMessage(
      "Max score must be greater than 0; weight within (0, 1].",
    ),
    "teacherGradeStudentCol": MessageLookupByLibrary.simpleMessage("Student"),
    "teacherGradeStudentError": m630,
    "teacherGradeSummary": MessageLookupByLibrary.simpleMessage("Summary"),
    "teacherGradeTableHint": MessageLookupByLibrary.simpleMessage(
      "Tap a column to enter · \"–\" not entered",
    ),
    "teacherGradeTypeAssignment": MessageLookupByLibrary.simpleMessage(
      "Assignment",
    ),
    "teacherGradeTypeAttendance": MessageLookupByLibrary.simpleMessage(
      "Attendance",
    ),
    "teacherGradeTypeFinal": MessageLookupByLibrary.simpleMessage("Final"),
    "teacherGradeTypeInvalid": m631,
    "teacherGradeTypeMidterm": MessageLookupByLibrary.simpleMessage("Midterm"),
    "teacherGradeTypeOther": MessageLookupByLibrary.simpleMessage("Other"),
    "teacherGradeTypeParticipation": MessageLookupByLibrary.simpleMessage(
      "Participation",
    ),
    "teacherGradeTypeProject": MessageLookupByLibrary.simpleMessage("Project"),
    "teacherGradeTypeQuiz": MessageLookupByLibrary.simpleMessage("Quick quiz"),
    "teacherGradeUncertainSave": MessageLookupByLibrary.simpleMessage(
      "It\'s unclear whether the grade batch was saved. Your drafts are kept. Go back and check the gradebook before entering more; don\'t resubmit.",
    ),
    "teacherGradeWeightShort": m632,
    "teacherGradebookEmpty": MessageLookupByLibrary.simpleMessage(
      "No students in the gradebook yet.",
    ),
    "teacherGradebookShort": MessageLookupByLibrary.simpleMessage("Gradebook"),
    "teacherGradebookTitle": MessageLookupByLibrary.simpleMessage(
      "Class gradebook",
    ),
    "teacherHomeAbsenceCount": m633,
    "teacherHomeAttendanceFor": m634,
    "teacherHomeAuthorCourses": MessageLookupByLibrary.simpleMessage(
      "Build courses",
    ),
    "teacherHomeAuthorCoursesSubtitle": MessageLookupByLibrary.simpleMessage(
      "Your content",
    ),
    "teacherHomeCompletedCount": m635,
    "teacherHomeDoneWord": MessageLookupByLibrary.simpleMessage("done"),
    "teacherHomeEmptyAction": MessageLookupByLibrary.simpleMessage(
      "View teaching schedule",
    ),
    "teacherHomeEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "You can check upcoming sessions or keep preparing materials.",
    ),
    "teacherHomeEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "You have no sessions today.",
    ),
    "teacherHomeGreetingName": m636,
    "teacherHomeInbox": MessageLookupByLibrary.simpleMessage("Inbox"),
    "teacherHomeMyClasses": MessageLookupByLibrary.simpleMessage("My classes"),
    "teacherHomeMyClassesSubtitle": MessageLookupByLibrary.simpleMessage(
      "Students & assignments",
    ),
    "teacherHomeNextSession": MessageLookupByLibrary.simpleMessage(
      "Next session",
    ),
    "teacherHomeNoSessionToday": MessageLookupByLibrary.simpleMessage(
      "No sessions today.",
    ),
    "teacherHomeOverlap": MessageLookupByLibrary.simpleMessage("Overlaps"),
    "teacherHomeOverlapWarning": MessageLookupByLibrary.simpleMessage(
      "Some sessions overlap. Check your schedule before starting.",
    ),
    "teacherHomeProfileSubtitle": MessageLookupByLibrary.simpleMessage(
      "Expertise, experience and certificates",
    ),
    "teacherHomeProjectedSession": MessageLookupByLibrary.simpleMessage(
      "Planned · session not created yet",
    ),
    "teacherHomeSessionCount": m637,
    "teacherHomeSessionEnded": m638,
    "teacherHomeSessionsWord": MessageLookupByLibrary.simpleMessage("sessions"),
    "teacherHomeTakeAttendance": MessageLookupByLibrary.simpleMessage(
      "Take attendance",
    ),
    "teacherHomeTeachingNow": MessageLookupByLibrary.simpleMessage(
      "Teaching now",
    ),
    "teacherHomeTeachingWork": MessageLookupByLibrary.simpleMessage(
      "Teaching tasks",
    ),
    "teacherHomeTodaySchedule": MessageLookupByLibrary.simpleMessage(
      "Today\'s schedule",
    ),
    "teacherHomeTodo": MessageLookupByLibrary.simpleMessage("Needs attention"),
    "teacherHomeToolsSubtitle": MessageLookupByLibrary.simpleMessage(
      "Classrooms, messaging and materials",
    ),
    "teacherHomeToolsTitle": MessageLookupByLibrary.simpleMessage(
      "Teaching tools",
    ),
    "teacherHomeUnmarked": MessageLookupByLibrary.simpleMessage("Not marked"),
    "teacherHomeViewSchedule": MessageLookupByLibrary.simpleMessage(
      "View schedule",
    ),
    "teacherHomeViewSession": MessageLookupByLibrary.simpleMessage(
      "View session",
    ),
    "teacherInsightAlertClosed": MessageLookupByLibrary.simpleMessage(
      "This alert is already closed.",
    ),
    "teacherInsightAllClasses": MessageLookupByLibrary.simpleMessage(
      "All classes",
    ),
    "teacherInsightAsgLate": MessageLookupByLibrary.simpleMessage("Late"),
    "teacherInsightAsgMissed": MessageLookupByLibrary.simpleMessage("Missing"),
    "teacherInsightAsgNotRequired": MessageLookupByLibrary.simpleMessage(
      "Not required",
    ),
    "teacherInsightAsgPending": MessageLookupByLibrary.simpleMessage("Not due"),
    "teacherInsightAsgSubmitted": MessageLookupByLibrary.simpleMessage(
      "Submitted",
    ),
    "teacherInsightAttendance": MessageLookupByLibrary.simpleMessage(
      "Attendance",
    ),
    "teacherInsightAvgScore": MessageLookupByLibrary.simpleMessage("Avg score"),
    "teacherInsightBandAverage": MessageLookupByLibrary.simpleMessage(
      "Average",
    ),
    "teacherInsightBandExcellent": MessageLookupByLibrary.simpleMessage(
      "Excellent",
    ),
    "teacherInsightBandGood": MessageLookupByLibrary.simpleMessage("Good"),
    "teacherInsightBandNeedsAttention": MessageLookupByLibrary.simpleMessage(
      "Needs attention",
    ),
    "teacherInsightCancelled": MessageLookupByLibrary.simpleMessage(
      "Cancelled",
    ),
    "teacherInsightDeadline": m639,
    "teacherInsightDismiss": MessageLookupByLibrary.simpleMessage("Dismiss"),
    "teacherInsightDismissed": MessageLookupByLibrary.simpleMessage(
      "Alert dismissed",
    ),
    "teacherInsightEmptyTab": MessageLookupByLibrary.simpleMessage(
      "No data yet",
    ),
    "teacherInsightFinalAverage": m640,
    "teacherInsightGroupHigh": MessageLookupByLibrary.simpleMessage(
      "High level",
    ),
    "teacherInsightGroupMedium": MessageLookupByLibrary.simpleMessage(
      "Medium level",
    ),
    "teacherInsightHasParent": MessageLookupByLibrary.simpleMessage(
      "parent linked",
    ),
    "teacherInsightJoined": m641,
    "teacherInsightLastActive": m642,
    "teacherInsightLevelHigh": MessageLookupByLibrary.simpleMessage("High"),
    "teacherInsightLevelMedium": MessageLookupByLibrary.simpleMessage("Medium"),
    "teacherInsightLevelNone": MessageLookupByLibrary.simpleMessage("OK"),
    "teacherInsightMessageParent": MessageLookupByLibrary.simpleMessage(
      "Message parent",
    ),
    "teacherInsightMessageStudent": MessageLookupByLibrary.simpleMessage(
      "Message student",
    ),
    "teacherInsightNoAlerts": MessageLookupByLibrary.simpleMessage(
      "No students need attention",
    ),
    "teacherInsightNoOpenAlerts": MessageLookupByLibrary.simpleMessage(
      "No open alerts",
    ),
    "teacherInsightNoParent": MessageLookupByLibrary.simpleMessage(
      "no parent linked",
    ),
    "teacherInsightNotRecorded": MessageLookupByLibrary.simpleMessage(
      "Not recorded",
    ),
    "teacherInsightPickParent": MessageLookupByLibrary.simpleMessage(
      "Choose a parent",
    ),
    "teacherInsightRowMetrics": m643,
    "teacherInsightSession": m644,
    "teacherInsightSignalAbsent": MessageLookupByLibrary.simpleMessage(
      "Repeated absences",
    ),
    "teacherInsightSignalAi": MessageLookupByLibrary.simpleMessage(
      "AI: needs attention",
    ),
    "teacherInsightSignalInactive": MessageLookupByLibrary.simpleMessage(
      "Not studying",
    ),
    "teacherInsightSignalMissed": MessageLookupByLibrary.simpleMessage(
      "Missed assignments",
    ),
    "teacherInsightSignalNoParent": MessageLookupByLibrary.simpleMessage(
      "No parent linked",
    ),
    "teacherInsightSignalScoreDrop": MessageLookupByLibrary.simpleMessage(
      "Score drop",
    ),
    "teacherInsightStreak": MessageLookupByLibrary.simpleMessage("Day streak"),
    "teacherInsightSubmission": MessageLookupByLibrary.simpleMessage(
      "Submitted",
    ),
    "teacherInsightTabAi": MessageLookupByLibrary.simpleMessage(
      "AI evaluations",
    ),
    "teacherInsightTabAlerts": MessageLookupByLibrary.simpleMessage("Alerts"),
    "teacherInsightTabAll": MessageLookupByLibrary.simpleMessage("All"),
    "teacherInsightTabAssignments": MessageLookupByLibrary.simpleMessage(
      "Assignments",
    ),
    "teacherInsightTabAttendance": MessageLookupByLibrary.simpleMessage(
      "Attendance",
    ),
    "teacherInsightTabAttention": m645,
    "teacherInsightTabGrades": MessageLookupByLibrary.simpleMessage("Grades"),
    "teacherKeepEditing": MessageLookupByLibrary.simpleMessage("Keep editing"),
    "teacherLeaveAll": MessageLookupByLibrary.simpleMessage("All"),
    "teacherLeaveApproved": MessageLookupByLibrary.simpleMessage("Approved"),
    "teacherLeaveCancel": MessageLookupByLibrary.simpleMessage(
      "Cancel request",
    ),
    "teacherLeaveCancelDone": MessageLookupByLibrary.simpleMessage(
      "Request cancelled",
    ),
    "teacherLeaveCancelTitle": MessageLookupByLibrary.simpleMessage(
      "Cancel this leave request?",
    ),
    "teacherLeaveCancelledStatus": MessageLookupByLibrary.simpleMessage(
      "Cancelled",
    ),
    "teacherLeaveEmpty": MessageLookupByLibrary.simpleMessage(
      "No requests yet",
    ),
    "teacherLeaveKeep": MessageLookupByLibrary.simpleMessage("Keep request"),
    "teacherLeaveMonthShort": m646,
    "teacherLeaveNew": MessageLookupByLibrary.simpleMessage("Request leave"),
    "teacherLeaveNoSessions": MessageLookupByLibrary.simpleMessage(
      "No upcoming sessions",
    ),
    "teacherLeaveNoSubstitute": MessageLookupByLibrary.simpleMessage("None"),
    "teacherLeavePending": MessageLookupByLibrary.simpleMessage("Pending"),
    "teacherLeavePickSession": MessageLookupByLibrary.simpleMessage(
      "Choose a session",
    ),
    "teacherLeaveReason": MessageLookupByLibrary.simpleMessage("Reason"),
    "teacherLeaveReasonRequired": MessageLookupByLibrary.simpleMessage(
      "Enter a reason",
    ),
    "teacherLeaveRejected": MessageLookupByLibrary.simpleMessage("Rejected"),
    "teacherLeaveReviewApprove": MessageLookupByLibrary.simpleMessage(
      "Approve",
    ),
    "teacherLeaveReviewApproveTitle": MessageLookupByLibrary.simpleMessage(
      "Approve this leave request?",
    ),
    "teacherLeaveReviewApproveWith": m647,
    "teacherLeaveReviewApproveWithout": MessageLookupByLibrary.simpleMessage(
      "No substitute; the session stays with the class\'s other teachers.",
    ),
    "teacherLeaveReviewApproved": MessageLookupByLibrary.simpleMessage(
      "Request approved",
    ),
    "teacherLeaveReviewEmpty": MessageLookupByLibrary.simpleMessage(
      "No requests to review",
    ),
    "teacherLeaveReviewErrClassArchived": MessageLookupByLibrary.simpleMessage(
      "The class is archived, so the request can\'t be approved. You can still reject it.",
    ),
    "teacherLeaveReviewErrForbidden": MessageLookupByLibrary.simpleMessage(
      "Only the class owner, primary teacher or organization admin can review this request.",
    ),
    "teacherLeaveReviewErrHasSubstitute": MessageLookupByLibrary.simpleMessage(
      "Someone else is already substituting this session. Change the session\'s substitute first.",
    ),
    "teacherLeaveReviewErrInvalidSubstitute":
        MessageLookupByLibrary.simpleMessage(
          "The substitute must be another teacher in the class\'s organization.",
        ),
    "teacherLeaveReviewErrNotFound": MessageLookupByLibrary.simpleMessage(
      "Leave request not found.",
    ),
    "teacherLeaveReviewErrNotPending": MessageLookupByLibrary.simpleMessage(
      "This request was already handled or withdrawn. Refresh to see its status.",
    ),
    "teacherLeaveReviewErrSessionCancelled": MessageLookupByLibrary.simpleMessage(
      "The session was cancelled, so the request can\'t be approved. Reject it instead.",
    ),
    "teacherLeaveReviewErrSessionEnded": MessageLookupByLibrary.simpleMessage(
      "The session has ended, so the request can\'t be approved. Reject it instead.",
    ),
    "teacherLeaveReviewErrSubstituteBusy": MessageLookupByLibrary.simpleMessage(
      "The substitute has another session at this time. Choose someone else.",
    ),
    "teacherLeaveReviewNoSubstitute": MessageLookupByLibrary.simpleMessage(
      "No substitute",
    ),
    "teacherLeaveReviewNote": m12,
    "teacherLeaveReviewNoteOptional": MessageLookupByLibrary.simpleMessage(
      "Note (optional)",
    ),
    "teacherLeaveReviewNoteTitle": MessageLookupByLibrary.simpleMessage(
      "Reviewer note",
    ),
    "teacherLeaveReviewProposed": MessageLookupByLibrary.simpleMessage(
      "Suggested substitute",
    ),
    "teacherLeaveReviewProposedSub": MessageLookupByLibrary.simpleMessage(
      "Suggested by the requester",
    ),
    "teacherLeaveReviewReject": MessageLookupByLibrary.simpleMessage("Reject"),
    "teacherLeaveReviewRejectNote": MessageLookupByLibrary.simpleMessage(
      "Note",
    ),
    "teacherLeaveReviewRejectNoteRequired":
        MessageLookupByLibrary.simpleMessage("Enter a reason for rejecting"),
    "teacherLeaveReviewRejectSub": MessageLookupByLibrary.simpleMessage(
      "The teacher will see this note",
    ),
    "teacherLeaveReviewRejectTitle": MessageLookupByLibrary.simpleMessage(
      "Reject request",
    ),
    "teacherLeaveReviewRejected": MessageLookupByLibrary.simpleMessage(
      "Request rejected",
    ),
    "teacherLeaveReviewSelf": MessageLookupByLibrary.simpleMessage(
      "You can\'t review your own leave request.",
    ),
    "teacherLeaveReviewSentAt": MessageLookupByLibrary.simpleMessage("Sent at"),
    "teacherLeaveReviewSubstituteShort": m648,
    "teacherLeaveReviewSubstituteTitle": MessageLookupByLibrary.simpleMessage(
      "Substitute",
    ),
    "teacherLeaveReviewUnknownTeacher": MessageLookupByLibrary.simpleMessage(
      "Teacher",
    ),
    "teacherLeaveReviewYou": MessageLookupByLibrary.simpleMessage("You"),
    "teacherLeaveReviewedAt": m649,
    "teacherLeaveSent": MessageLookupByLibrary.simpleMessage(
      "Leave request sent",
    ),
    "teacherLeaveSession": MessageLookupByLibrary.simpleMessage("Session"),
    "teacherLeaveSessionHint": MessageLookupByLibrary.simpleMessage(
      "Only your upcoming sessions can be chosen",
    ),
    "teacherLeaveSubmit": MessageLookupByLibrary.simpleMessage("Send request"),
    "teacherLeaveSubstitute": MessageLookupByLibrary.simpleMessage(
      "Substitute teacher (optional)",
    ),
    "teacherLeaveSubstituteSub": m650,
    "teacherLeaveTabMine": MessageLookupByLibrary.simpleMessage("Mine"),
    "teacherLeaveTabReview": m651,
    "teacherLeaveTitle": MessageLookupByLibrary.simpleMessage("Leave requests"),
    "teacherLessonAddContent": MessageLookupByLibrary.simpleMessage(
      "Add content",
    ),
    "teacherLessonContentsActions": MessageLookupByLibrary.simpleMessage(
      "Content actions",
    ),
    "teacherLessonContentsDelete": MessageLookupByLibrary.simpleMessage(
      "Delete content",
    ),
    "teacherLessonContentsDeleteBody": MessageLookupByLibrary.simpleMessage(
      "Remove the content from the lesson. Linked quizzes/coding exercises are kept.",
    ),
    "teacherLessonContentsDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Delete content?",
    ),
    "teacherLessonContentsEmpty": MessageLookupByLibrary.simpleMessage(
      "No content yet. Add an article, video, quiz or coding exercise.",
    ),
    "teacherLessonContentsReadOnly": MessageLookupByLibrary.simpleMessage(
      "Read-only: the course status doesn\'t allow editing.",
    ),
    "teacherLessonFieldMandatory": MessageLookupByLibrary.simpleMessage(
      "Required lesson",
    ),
    "teacherLessonFieldMinutes": MessageLookupByLibrary.simpleMessage(
      "Duration (minutes)",
    ),
    "teacherLessonFieldPreview": MessageLookupByLibrary.simpleMessage(
      "Allow preview",
    ),
    "teacherLessonMinutes": m652,
    "teacherLessonMinutesError": MessageLookupByLibrary.simpleMessage(
      "Enter a non-negative number of minutes",
    ),
    "teacherLessonOpenContent": MessageLookupByLibrary.simpleMessage(
      "Open lesson content",
    ),
    "teacherLessonPreview": MessageLookupByLibrary.simpleMessage("Preview"),
    "teacherLiveCameraOff": MessageLookupByLibrary.simpleMessage(
      "Turn off camera",
    ),
    "teacherLiveCameraOffNote": MessageLookupByLibrary.simpleMessage(
      "Camera is off",
    ),
    "teacherLiveCameraOn": MessageLookupByLibrary.simpleMessage(
      "Turn on camera",
    ),
    "teacherLiveChatEmpty": MessageLookupByLibrary.simpleMessage(
      "No messages in this session yet.",
    ),
    "teacherLiveChatHint": MessageLookupByLibrary.simpleMessage(
      "Message the class…",
    ),
    "teacherLiveClassLabel": MessageLookupByLibrary.simpleMessage("Class"),
    "teacherLiveConnect": MessageLookupByLibrary.simpleMessage(
      "Connect to classroom",
    ),
    "teacherLiveConnecting": MessageLookupByLibrary.simpleMessage(
      "Connecting…",
    ),
    "teacherLiveCreateInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a name of at least 3 characters and choose a class.",
    ),
    "teacherLiveCreateNote": MessageLookupByLibrary.simpleMessage(
      "The room is created in waiting status. It only starts when you\'re ready.",
    ),
    "teacherLiveCreateRoom": MessageLookupByLibrary.simpleMessage(
      "Create room",
    ),
    "teacherLiveCreateTitle": MessageLookupByLibrary.simpleMessage(
      "Create classroom",
    ),
    "teacherLiveCreating": MessageLookupByLibrary.simpleMessage("Creating…"),
    "teacherLiveDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "The classroom that hasn\'t started will be deleted.",
    ),
    "teacherLiveDeleteMessage2": MessageLookupByLibrary.simpleMessage(
      "Delete message",
    ),
    "teacherLiveDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Delete classroom?",
    ),
    "teacherLiveDeleteUnstarted": MessageLookupByLibrary.simpleMessage(
      "Delete unstarted room",
    ),
    "teacherLiveDeviceFailed": m653,
    "teacherLiveEditAction": MessageLookupByLibrary.simpleMessage("Edit"),
    "teacherLiveEditDescription": MessageLookupByLibrary.simpleMessage(
      "Description",
    ),
    "teacherLiveEditLockedNote": MessageLookupByLibrary.simpleMessage(
      "This session has started or ended: only the title and description can be changed",
    ),
    "teacherLiveEditSaved": MessageLookupByLibrary.simpleMessage(
      "Changes saved",
    ),
    "teacherLiveEditTextOnly": MessageLookupByLibrary.simpleMessage(
      "Edit title, description",
    ),
    "teacherLiveEditTitle": MessageLookupByLibrary.simpleMessage(
      "Edit live session",
    ),
    "teacherLiveEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Create a room for your class or view the other pages.",
    ),
    "teacherLiveEmptyShort": MessageLookupByLibrary.simpleMessage(
      "No live sessions yet",
    ),
    "teacherLiveEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No online sessions on this page",
    ),
    "teacherLiveEnd": MessageLookupByLibrary.simpleMessage("End session"),
    "teacherLiveEndMessage": MessageLookupByLibrary.simpleMessage(
      "All participants will leave the room.",
    ),
    "teacherLiveEndShort": MessageLookupByLibrary.simpleMessage("End"),
    "teacherLiveEndTitle": MessageLookupByLibrary.simpleMessage("End session?"),
    "teacherLiveEnded": MessageLookupByLibrary.simpleMessage(
      "The session has ended.",
    ),
    "teacherLiveInRoom": MessageLookupByLibrary.simpleMessage("in the room"),
    "teacherLiveJoin": MessageLookupByLibrary.simpleMessage("Enter classroom"),
    "teacherLiveJoinMissing": MessageLookupByLibrary.simpleMessage(
      "Classroom details weren\'t received.",
    ),
    "teacherLiveKick": MessageLookupByLibrary.simpleMessage("Ask to leave"),
    "teacherLiveKickConfirm": MessageLookupByLibrary.simpleMessage(
      "Ask this person to leave the room?",
    ),
    "teacherLiveLeave": MessageLookupByLibrary.simpleMessage("Leave room"),
    "teacherLiveListTitle": m654,
    "teacherLiveMediaOffNote": MessageLookupByLibrary.simpleMessage(
      "Camera and microphone are off by default. Turn them on after joining.",
    ),
    "teacherLiveMembers": MessageLookupByLibrary.simpleMessage("Members"),
    "teacherLiveMicOff": MessageLookupByLibrary.simpleMessage(
      "Turn off microphone",
    ),
    "teacherLiveMicOn": MessageLookupByLibrary.simpleMessage(
      "Turn on microphone",
    ),
    "teacherLiveMore": MessageLookupByLibrary.simpleMessage("More actions"),
    "teacherLiveMuteConfirm": MessageLookupByLibrary.simpleMessage(
      "Mute this person?",
    ),
    "teacherLiveNoVideo": MessageLookupByLibrary.simpleMessage(
      "No video yet. Turn on the camera to start.",
    ),
    "teacherLiveOnAir": MessageLookupByLibrary.simpleMessage("On air"),
    "teacherLiveParticipantsTitle": MessageLookupByLibrary.simpleMessage(
      "Participants",
    ),
    "teacherLivePin": MessageLookupByLibrary.simpleMessage("Pin"),
    "teacherLiveRecActions": MessageLookupByLibrary.simpleMessage(
      "Recording actions",
    ),
    "teacherLiveRecActive": m655,
    "teacherLiveRecActiveNoTime": MessageLookupByLibrary.simpleMessage(
      "Recording",
    ),
    "teacherLiveRecAddAction": MessageLookupByLibrary.simpleMessage("Add"),
    "teacherLiveRecAddLink": MessageLookupByLibrary.simpleMessage(
      "Add external link",
    ),
    "teacherLiveRecAddTitle": MessageLookupByLibrary.simpleMessage(
      "Add external recording",
    ),
    "teacherLiveRecAlreadyOn": MessageLookupByLibrary.simpleMessage(
      "This session is already being recorded.",
    ),
    "teacherLiveRecAuto": MessageLookupByLibrary.simpleMessage("Automatic"),
    "teacherLiveRecDate": MessageLookupByLibrary.simpleMessage("Date"),
    "teacherLiveRecDeleteBody": m656,
    "teacherLiveRecDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Delete recording?",
    ),
    "teacherLiveRecDuration": MessageLookupByLibrary.simpleMessage("Duration"),
    "teacherLiveRecExternal": MessageLookupByLibrary.simpleMessage(
      "External link",
    ),
    "teacherLiveRecFailed": MessageLookupByLibrary.simpleMessage("Failed"),
    "teacherLiveRecImport": MessageLookupByLibrary.simpleMessage(
      "Save to storage",
    ),
    "teacherLiveRecImportBusy": MessageLookupByLibrary.simpleMessage(
      "Too many imports running, try later",
    ),
    "teacherLiveRecImportDone": MessageLookupByLibrary.simpleMessage(
      "In storage",
    ),
    "teacherLiveRecImportFailed": MessageLookupByLibrary.simpleMessage(
      "Import failed",
    ),
    "teacherLiveRecImportPendingError": MessageLookupByLibrary.simpleMessage(
      "Can\'t delete while importing",
    ),
    "teacherLiveRecImportStarted": MessageLookupByLibrary.simpleMessage(
      "Importing in the background",
    ),
    "teacherLiveRecImported": MessageLookupByLibrary.simpleMessage(
      "Already in storage",
    ),
    "teacherLiveRecImporting": MessageLookupByLibrary.simpleMessage(
      "Importing",
    ),
    "teacherLiveRecJoined": MessageLookupByLibrary.simpleMessage("Attended"),
    "teacherLiveRecLimit": MessageLookupByLibrary.simpleMessage(
      "Recording limit reached for this session",
    ),
    "teacherLiveRecNone": MessageLookupByLibrary.simpleMessage(
      "No recording for this session",
    ),
    "teacherLiveRecOn": MessageLookupByLibrary.simpleMessage("REC"),
    "teacherLiveRecOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t open the recording link.",
    ),
    "teacherLiveRecPart": m657,
    "teacherLiveRecPartError": MessageLookupByLibrary.simpleMessage(
      "Part must be 1–100",
    ),
    "teacherLiveRecPartField": MessageLookupByLibrary.simpleMessage(
      "Part (optional)",
    ),
    "teacherLiveRecProcessing": MessageLookupByLibrary.simpleMessage(
      "Processing",
    ),
    "teacherLiveRecSection": MessageLookupByLibrary.simpleMessage("Recordings"),
    "teacherLiveRecShort": MessageLookupByLibrary.simpleMessage("Rec"),
    "teacherLiveRecStart": MessageLookupByLibrary.simpleMessage(
      "Start recording",
    ),
    "teacherLiveRecStarted": MessageLookupByLibrary.simpleMessage(
      "Recording started",
    ),
    "teacherLiveRecStop": MessageLookupByLibrary.simpleMessage(
      "Stop recording",
    ),
    "teacherLiveRecStopped": MessageLookupByLibrary.simpleMessage(
      "Recording stopped",
    ),
    "teacherLiveRecUnavailable": MessageLookupByLibrary.simpleMessage(
      "Recording isn\'t available on this server yet.",
    ),
    "teacherLiveRecUrl": MessageLookupByLibrary.simpleMessage("Video link"),
    "teacherLiveReconnecting": MessageLookupByLibrary.simpleMessage(
      "Reconnecting…",
    ),
    "teacherLiveReconnectingKeepOpen": MessageLookupByLibrary.simpleMessage(
      "Reconnecting. Please keep the screen open.",
    ),
    "teacherLiveReconnectingShort": MessageLookupByLibrary.simpleMessage(
      "Reconnecting",
    ),
    "teacherLiveRecordingLink": MessageLookupByLibrary.simpleMessage(
      "Recording",
    ),
    "teacherLiveRoomTitle": MessageLookupByLibrary.simpleMessage("Classroom"),
    "teacherLiveScheduledAt": m658,
    "teacherLiveSearchHint": MessageLookupByLibrary.simpleMessage("Search"),
    "teacherLiveSessionNameLabel": MessageLookupByLibrary.simpleMessage(
      "Session name",
    ),
    "teacherLiveSessionTitle": MessageLookupByLibrary.simpleMessage(
      "Online session",
    ),
    "teacherLiveStart": MessageLookupByLibrary.simpleMessage("Start session"),
    "teacherLiveStartMessage": MessageLookupByLibrary.simpleMessage(
      "Students in the class can join right away.",
    ),
    "teacherLiveStartShort": MessageLookupByLibrary.simpleMessage("Start"),
    "teacherLiveStartTitle": MessageLookupByLibrary.simpleMessage(
      "Start this live session?",
    ),
    "teacherLiveStatsAvg": MessageLookupByLibrary.simpleMessage("avg. watch"),
    "teacherLiveStatsMessages": MessageLookupByLibrary.simpleMessage(
      "messages",
    ),
    "teacherLiveStatsPeak": MessageLookupByLibrary.simpleMessage(
      "peak viewers",
    ),
    "teacherLiveStatsTitle": MessageLookupByLibrary.simpleMessage(
      "This session\'s stats",
    ),
    "teacherLiveStatusEnded": MessageLookupByLibrary.simpleMessage("Ended"),
    "teacherLiveStatusLive": MessageLookupByLibrary.simpleMessage(
      "In progress",
    ),
    "teacherLiveStatusOverdue": MessageLookupByLibrary.simpleMessage(
      "Not started · Overdue",
    ),
    "teacherLiveStatusScheduled": MessageLookupByLibrary.simpleMessage(
      "Not started",
    ),
    "teacherLiveStatusUpdating": MessageLookupByLibrary.simpleMessage(
      "Updating status",
    ),
    "teacherLiveTabChat": MessageLookupByLibrary.simpleMessage("Chat"),
    "teacherLiveTabVideo": MessageLookupByLibrary.simpleMessage("Video"),
    "teacherLiveTabWhiteboard": MessageLookupByLibrary.simpleMessage(
      "Whiteboard",
    ),
    "teacherLiveUnpin": MessageLookupByLibrary.simpleMessage("Unpin"),
    "teacherLiveWatching": MessageLookupByLibrary.simpleMessage("watching"),
    "teacherLiveYourCamera": MessageLookupByLibrary.simpleMessage(
      "Your camera",
    ),
    "teacherLoadingContent": MessageLookupByLibrary.simpleMessage(
      "Loading content",
    ),
    "teacherManageAcceptedRate": MessageLookupByLibrary.simpleMessage(
      "all tests passed",
    ),
    "teacherManageAttempts": m659,
    "teacherManageAutoZero": MessageLookupByLibrary.simpleMessage("Auto zero"),
    "teacherManageAwaiting": MessageLookupByLibrary.simpleMessage(
      "to finalize",
    ),
    "teacherManageClose": MessageLookupByLibrary.simpleMessage(
      "Close submissions",
    ),
    "teacherManageCloseConfirm": MessageLookupByLibrary.simpleMessage(
      "Close submissions?",
    ),
    "teacherManageCloseHint": MessageLookupByLibrary.simpleMessage(
      "Stop accepting now; submissions being judged still finish",
    ),
    "teacherManageCloseMessage": MessageLookupByLibrary.simpleMessage(
      "Students can no longer submit, except those with an active personal extension.",
    ),
    "teacherManageClosedToast": MessageLookupByLibrary.simpleMessage(
      "Submissions closed",
    ),
    "teacherManageCopyTitle": MessageLookupByLibrary.simpleMessage(
      "Copy title",
    ),
    "teacherManageDuplicate": MessageLookupByLibrary.simpleMessage(
      "Duplicate to another class",
    ),
    "teacherManageDuplicateHint": MessageLookupByLibrary.simpleMessage(
      "Copies the statement and test cases, not submissions",
    ),
    "teacherManageDuplicateTitle": MessageLookupByLibrary.simpleMessage(
      "Duplicate assignment",
    ),
    "teacherManageDuplicatedToast": m660,
    "teacherManageErrAlreadyClosed": MessageLookupByLibrary.simpleMessage(
      "Submissions are already closed.",
    ),
    "teacherManageErrClosed": MessageLookupByLibrary.simpleMessage(
      "The assignment is closed to new submissions.",
    ),
    "teacherManageErrDeadlinePassed": MessageLookupByLibrary.simpleMessage(
      "The deadline has passed.",
    ),
    "teacherManageErrDueInPast": MessageLookupByLibrary.simpleMessage(
      "The deadline must be in the future.",
    ),
    "teacherManageErrExtendNotLater": MessageLookupByLibrary.simpleMessage(
      "The new deadline must be after the current one.",
    ),
    "teacherManageErrExtensionExists": MessageLookupByLibrary.simpleMessage(
      "An extension request is already pending.",
    ),
    "teacherManageErrExtensionNotPending": MessageLookupByLibrary.simpleMessage(
      "The extension request was already handled.",
    ),
    "teacherManageErrExtensionTooLong": MessageLookupByLibrary.simpleMessage(
      "Extensions are limited to 30 days after the deadline.",
    ),
    "teacherManageErrExtensionUntil": MessageLookupByLibrary.simpleMessage(
      "The new date must be after the current deadline and in the future.",
    ),
    "teacherManageErrNoClass": MessageLookupByLibrary.simpleMessage(
      "This assignment is not linked to a class, so it has no student list.",
    ),
    "teacherManageErrNoDeadline": MessageLookupByLibrary.simpleMessage(
      "The assignment has no deadline, so no extension is needed.",
    ),
    "teacherManageErrNoTestCases": MessageLookupByLibrary.simpleMessage(
      "A coding assignment needs at least one test case.",
    ),
    "teacherManageErrNotAutoJudged": MessageLookupByLibrary.simpleMessage(
      "Only test-judged coding assignments can be regraded.",
    ),
    "teacherManageErrNotClosed": MessageLookupByLibrary.simpleMessage(
      "Submissions are already open.",
    ),
    "teacherManageErrNotOverdue": MessageLookupByLibrary.simpleMessage(
      "Zero grades are only allowed after the submission window (including grace and late days) ends or the assignment is closed.",
    ),
    "teacherManageErrNotPublished": MessageLookupByLibrary.simpleMessage(
      "The assignment is not published.",
    ),
    "teacherManageErrNothingToRemind": MessageLookupByLibrary.simpleMessage(
      "No students left to remind.",
    ),
    "teacherManageErrReminderCooldown": MessageLookupByLibrary.simpleMessage(
      "The student was just reminded; you can remind again after 24 hours.",
    ),
    "teacherManageErrStudentNotInClass": MessageLookupByLibrary.simpleMessage(
      "The student is not in this assignment\'s class.",
    ),
    "teacherManageExtApprove": MessageLookupByLibrary.simpleMessage("Approve"),
    "teacherManageExtApproved": MessageLookupByLibrary.simpleMessage(
      "Approved",
    ),
    "teacherManageExtApprovedToast": MessageLookupByLibrary.simpleMessage(
      "Extension approved",
    ),
    "teacherManageExtDone": MessageLookupByLibrary.simpleMessage("Handled"),
    "teacherManageExtEmpty": MessageLookupByLibrary.simpleMessage(
      "No extension requests yet.",
    ),
    "teacherManageExtHandle": MessageLookupByLibrary.simpleMessage("Review"),
    "teacherManageExtNote": MessageLookupByLibrary.simpleMessage(
      "Note (optional)",
    ),
    "teacherManageExtPending": m661,
    "teacherManageExtReject": MessageLookupByLibrary.simpleMessage("Reject"),
    "teacherManageExtRejected": MessageLookupByLibrary.simpleMessage(
      "Rejected",
    ),
    "teacherManageExtRejectedToast": MessageLookupByLibrary.simpleMessage(
      "Extension rejected",
    ),
    "teacherManageExtRow": m662,
    "teacherManageExtSent": m663,
    "teacherManageExtSheetTitle": m664,
    "teacherManageExtUntil": MessageLookupByLibrary.simpleMessage("Until"),
    "teacherManageExtUntilHint": MessageLookupByLibrary.simpleMessage(
      "You can change it, up to 30 days after the deadline",
    ),
    "teacherManageExtendAll": MessageLookupByLibrary.simpleMessage(
      "Extend deadline",
    ),
    "teacherManageExtendAllHint": MessageLookupByLibrary.simpleMessage(
      "Move the deadline for the whole class",
    ),
    "teacherManageExtendTitle": MessageLookupByLibrary.simpleMessage(
      "Extend deadline",
    ),
    "teacherManageExtendedToast": m665,
    "teacherManageExtensionActive": m666,
    "teacherManageExtensionCount": MessageLookupByLibrary.simpleMessage(
      "extension requests",
    ),
    "teacherManageExtensionPending": m667,
    "teacherManageFailedTests": MessageLookupByLibrary.simpleMessage(
      "Most failed tests",
    ),
    "teacherManageFinalizeAcceptedOnly": MessageLookupByLibrary.simpleMessage(
      "Only submissions passing every test",
    ),
    "teacherManageFinalizeCount": m668,
    "teacherManageFinalizeCreate": MessageLookupByLibrary.simpleMessage(
      "Finalize with the judge score",
    ),
    "teacherManageFinalizeKeep": MessageLookupByLibrary.simpleMessage(
      "Keep manual grades",
    ),
    "teacherManageFinalizeNote": MessageLookupByLibrary.simpleMessage(
      "Finalized grades are not regraded when test cases change.",
    ),
    "teacherManageFinalizeNothing": MessageLookupByLibrary.simpleMessage(
      "Nothing to finalize.",
    ),
    "teacherManageFinalizePreview": MessageLookupByLibrary.simpleMessage(
      "Preview only, nothing has changed yet",
    ),
    "teacherManageFinalizeReplace": MessageLookupByLibrary.simpleMessage(
      "Replace auto zeros",
    ),
    "teacherManageFinalizeSkipped": MessageLookupByLibrary.simpleMessage(
      "Skipped",
    ),
    "teacherManageFinalizeTitle": m669,
    "teacherManageFinalizedToast": m670,
    "teacherManageKindCode": MessageLookupByLibrary.simpleMessage("Code"),
    "teacherManageKindEssay": MessageLookupByLibrary.simpleMessage("Essay"),
    "teacherManageKindQuiz": MessageLookupByLibrary.simpleMessage(
      "Multiple choice",
    ),
    "teacherManageLate": MessageLookupByLibrary.simpleMessage("late"),
    "teacherManageLateCount": MessageLookupByLibrary.simpleMessage("late"),
    "teacherManageMenuTitle": MessageLookupByLibrary.simpleMessage(
      "Assignment",
    ),
    "teacherManageNewDeadline": MessageLookupByLibrary.simpleMessage(
      "New deadline",
    ),
    "teacherManageNewDeadlineRequired": MessageLookupByLibrary.simpleMessage(
      "Pick a new deadline.",
    ),
    "teacherManageNoGraded": MessageLookupByLibrary.simpleMessage(
      "No graded submissions yet.",
    ),
    "teacherManageNoTargetClass": MessageLookupByLibrary.simpleMessage(
      "You do not manage any other class.",
    ),
    "teacherManageNotSubmittedSection": m671,
    "teacherManageQualityCompile": m672,
    "teacherManageQualityHotspot": m673,
    "teacherManageQualityLowAccepted": m674,
    "teacherManageQualityTitle": MessageLookupByLibrary.simpleMessage(
      "Review the assignment",
    ),
    "teacherManageReadOnly": MessageLookupByLibrary.simpleMessage(
      "You can only view this assignment.",
    ),
    "teacherManageRegrade": MessageLookupByLibrary.simpleMessage("Regrade"),
    "teacherManageRegradeConfirm": MessageLookupByLibrary.simpleMessage(
      "Regrade submissions?",
    ),
    "teacherManageRegradeFinalized": m675,
    "teacherManageRegradeHint": MessageLookupByLibrary.simpleMessage(
      "Regrade unfinalized submissions with the current test cases",
    ),
    "teacherManageRegradeToast": m676,
    "teacherManageRegrading": MessageLookupByLibrary.simpleMessage(
      "Regrading after test cases changed",
    ),
    "teacherManageRemind": MessageLookupByLibrary.simpleMessage("Remind"),
    "teacherManageRemindAgainAt": m677,
    "teacherManageRemindAll": m678,
    "teacherManageRemindSkipped": m679,
    "teacherManageRemindedOn": m680,
    "teacherManageRemindedToast": m681,
    "teacherManageReopen": MessageLookupByLibrary.simpleMessage(
      "Reopen submissions",
    ),
    "teacherManageReopenHint": MessageLookupByLibrary.simpleMessage(
      "Students can submit again until the deadline",
    ),
    "teacherManageReopenedToast": MessageLookupByLibrary.simpleMessage(
      "Submissions reopened",
    ),
    "teacherManageRosterEmpty": MessageLookupByLibrary.simpleMessage(
      "The class has no students yet.",
    ),
    "teacherManageScoreDistribution": MessageLookupByLibrary.simpleMessage(
      "Score distribution",
    ),
    "teacherManageStateFinalized": MessageLookupByLibrary.simpleMessage(
      "finalized",
    ),
    "teacherManageStateJudgeError": MessageLookupByLibrary.simpleMessage(
      "Judge error",
    ),
    "teacherManageStateJudging": MessageLookupByLibrary.simpleMessage(
      "Judging",
    ),
    "teacherManageStateManual": MessageLookupByLibrary.simpleMessage(
      "Needs manual grading",
    ),
    "teacherManageStateStuck": MessageLookupByLibrary.simpleMessage(
      "Stuck in judging",
    ),
    "teacherManageStatusPastDue": MessageLookupByLibrary.simpleMessage(
      "Past due",
    ),
    "teacherManageStatusScheduled": MessageLookupByLibrary.simpleMessage(
      "Scheduled",
    ),
    "teacherManageSubmittedOn": m682,
    "teacherManageTabExtensions": MessageLookupByLibrary.simpleMessage(
      "Extensions",
    ),
    "teacherManageTabStats": MessageLookupByLibrary.simpleMessage("Statistics"),
    "teacherManageTabStudents": MessageLookupByLibrary.simpleMessage(
      "Students",
    ),
    "teacherManageTargetClass": MessageLookupByLibrary.simpleMessage(
      "Target class",
    ),
    "teacherManageTestFailed": m683,
    "teacherManageTestHidden": MessageLookupByLibrary.simpleMessage("hidden"),
    "teacherManageTestNumber": m684,
    "teacherManageTests": m685,
    "teacherManageUndoZero": MessageLookupByLibrary.simpleMessage("Undo"),
    "teacherManageUndoZeroToast": MessageLookupByLibrary.simpleMessage(
      "Zero grade removed",
    ),
    "teacherManageView": MessageLookupByLibrary.simpleMessage("View"),
    "teacherManageZero": MessageLookupByLibrary.simpleMessage(
      "Give zero to missing students",
    ),
    "teacherManageZeroAction": MessageLookupByLibrary.simpleMessage(
      "Give zero",
    ),
    "teacherManageZeroConfirm": m686,
    "teacherManageZeroHint": MessageLookupByLibrary.simpleMessage(
      "Only after the deadline",
    ),
    "teacherManageZeroMessage": MessageLookupByLibrary.simpleMessage(
      "Students who did not submit get zero. You can undo each one from the list.",
    ),
    "teacherManageZeroToast": m687,
    "teacherMessagesChooseStudent": MessageLookupByLibrary.simpleMessage(
      "Choose student",
    ),
    "teacherMessagesConversation": MessageLookupByLibrary.simpleMessage(
      "Conversation",
    ),
    "teacherMessagesEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Choose a student in a class or course to discuss lessons.",
    ),
    "teacherMessagesEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Start a conversation",
    ),
    "teacherMessagesNew": MessageLookupByLibrary.simpleMessage("New message"),
    "teacherMessagesNoMessages": MessageLookupByLibrary.simpleMessage(
      "No messages yet",
    ),
    "teacherMessagesSearch": MessageLookupByLibrary.simpleMessage(
      "Search conversations",
    ),
    "teacherMinTwoChars": MessageLookupByLibrary.simpleMessage(
      "Enter at least 2 characters",
    ),
    "teacherMoneyHide": MessageLookupByLibrary.simpleMessage("Hide amounts"),
    "teacherMoneyShow": MessageLookupByLibrary.simpleMessage("Show amounts"),
    "teacherMoveDown": MessageLookupByLibrary.simpleMessage("Move down"),
    "teacherMoveUp": MessageLookupByLibrary.simpleMessage("Move up"),
    "teacherNameLength3": MessageLookupByLibrary.simpleMessage(
      "Name must be 3 to 255 characters",
    ),
    "teacherNavAccount": MessageLookupByLibrary.simpleMessage("Account"),
    "teacherNavClasses": MessageLookupByLibrary.simpleMessage("Classes"),
    "teacherNavCourses": MessageLookupByLibrary.simpleMessage("Courses"),
    "teacherNavSchedule": MessageLookupByLibrary.simpleMessage("Schedule"),
    "teacherNavToday": MessageLookupByLibrary.simpleMessage("Today"),
    "teacherNext": MessageLookupByLibrary.simpleMessage("Next"),
    "teacherNextPage": MessageLookupByLibrary.simpleMessage("Next page"),
    "teacherOutlineActions": MessageLookupByLibrary.simpleMessage("Actions"),
    "teacherOutlineAddLesson": MessageLookupByLibrary.simpleMessage(
      "Add lesson",
    ),
    "teacherOutlineAddLessonToSection": MessageLookupByLibrary.simpleMessage(
      "Add lesson to chapter",
    ),
    "teacherOutlineAddSection": MessageLookupByLibrary.simpleMessage(
      "Add chapter",
    ),
    "teacherOutlineDeleteLessonBody": m688,
    "teacherOutlineDeleteLessonTitle": MessageLookupByLibrary.simpleMessage(
      "Delete lesson?",
    ),
    "teacherOutlineDeleteSectionBody": m689,
    "teacherOutlineDeleteSectionTitle": MessageLookupByLibrary.simpleMessage(
      "Delete chapter?",
    ),
    "teacherOutlineEditInfo": MessageLookupByLibrary.simpleMessage(
      "Edit details",
    ),
    "teacherOutlineEditLesson": MessageLookupByLibrary.simpleMessage(
      "Edit lesson",
    ),
    "teacherOutlineEditSection": MessageLookupByLibrary.simpleMessage(
      "Edit chapter",
    ),
    "teacherOutlineEmpty": MessageLookupByLibrary.simpleMessage(
      "No chapters yet. Add the first chapter to start building the curriculum.",
    ),
    "teacherOutlineHintReadOnly": MessageLookupByLibrary.simpleMessage(
      "Open each chapter to see its lessons and materials.",
    ),
    "teacherOutlineHintWritable": MessageLookupByLibrary.simpleMessage(
      "Organize knowledge by chapter. Open a lesson to write its content.",
    ),
    "teacherOutlineReadOnlyBody": MessageLookupByLibrary.simpleMessage(
      "The curriculum is read-only due to the course\'s current status.",
    ),
    "teacherOutlineReadOnlyTitle": MessageLookupByLibrary.simpleMessage(
      "View-only curriculum",
    ),
    "teacherOutlineSummary": m690,
    "teacherPage": m691,
    "teacherPageNumber": m692,
    "teacherPageOf": m693,
    "teacherPeopleAddMember": MessageLookupByLibrary.simpleMessage(
      "Add member",
    ),
    "teacherPeopleChoose": MessageLookupByLibrary.simpleMessage(
      "Choose a match",
    ),
    "teacherPeopleEmpty": MessageLookupByLibrary.simpleMessage(
      "No members yet.",
    ),
    "teacherPeopleFieldKeyword": MessageLookupByLibrary.simpleMessage(
      "Keyword",
    ),
    "teacherPeopleFieldRole": MessageLookupByLibrary.simpleMessage("Role"),
    "teacherPeopleFindStudent": MessageLookupByLibrary.simpleMessage(
      "Find students by name",
    ),
    "teacherPeopleFindTeacher": MessageLookupByLibrary.simpleMessage(
      "Find teachers by name",
    ),
    "teacherPeopleKeywordRequired": MessageLookupByLibrary.simpleMessage(
      "Enter a name to search.",
    ),
    "teacherPeopleMemberFallback": MessageLookupByLibrary.simpleMessage(
      "Member",
    ),
    "teacherPeopleNoMatch": MessageLookupByLibrary.simpleMessage(
      "No one found who can be added.",
    ),
    "teacherPeopleNotChosen": MessageLookupByLibrary.simpleMessage(
      "No one selected.",
    ),
    "teacherPeopleRemove": MessageLookupByLibrary.simpleMessage(
      "Remove from class",
    ),
    "teacherPeopleRemoveConfirm": MessageLookupByLibrary.simpleMessage(
      "Remove this person from the class?",
    ),
    "teacherPeopleRoleInvalid": MessageLookupByLibrary.simpleMessage(
      "Role must be primary or assistant.",
    ),
    "teacherPreviewBanner": MessageLookupByLibrary.simpleMessage(
      "Sample data · UI preview only",
    ),
    "teacherPrevious": MessageLookupByLibrary.simpleMessage("Previous"),
    "teacherPreviousPage": MessageLookupByLibrary.simpleMessage(
      "Previous page",
    ),
    "teacherProcessing": MessageLookupByLibrary.simpleMessage("Processing…"),
    "teacherProfessionalExperienceInvalid":
        MessageLookupByLibrary.simpleMessage("Enter a whole number from 0."),
    "teacherProfessionalFieldRequired": MessageLookupByLibrary.simpleMessage(
      "Please fill in this information.",
    ),
    "teacherProfessionalIntro": MessageLookupByLibrary.simpleMessage(
      "Complete your professional information to submit your teacher application for review.",
    ),
    "teacherProfessionalNeedsInfo": MessageLookupByLibrary.simpleMessage(
      "Needs more information",
    ),
    "teacherProfessionalRejectedNote": MessageLookupByLibrary.simpleMessage(
      "Saving changes doesn\'t resubmit your profile. Go back to the status page to submit for review.",
    ),
    "teacherProfessionalSave": MessageLookupByLibrary.simpleMessage(
      "Save profile",
    ),
    "teacherProfessionalSubmit": MessageLookupByLibrary.simpleMessage(
      "Submit profile",
    ),
    "teacherProfessionalTitle": MessageLookupByLibrary.simpleMessage(
      "Professional profile",
    ),
    "teacherProfessionalUnsavedTitle": MessageLookupByLibrary.simpleMessage(
      "Unsaved profile",
    ),
    "teacherPublicAbout": MessageLookupByLibrary.simpleMessage("About"),
    "teacherPublicCourseSub": m694,
    "teacherPublicCourses": MessageLookupByLibrary.simpleMessage("courses"),
    "teacherPublicCoursesTitle": MessageLookupByLibrary.simpleMessage(
      "Courses",
    ),
    "teacherPublicEdit": MessageLookupByLibrary.simpleMessage(
      "Edit teaching profile",
    ),
    "teacherPublicFree": MessageLookupByLibrary.simpleMessage("Free"),
    "teacherPublicHidden": MessageLookupByLibrary.simpleMessage(
      "Your profile is hidden: students only see your name and published courses.",
    ),
    "teacherPublicNoCourses": MessageLookupByLibrary.simpleMessage(
      "No published courses yet",
    ),
    "teacherPublicNoReviews": MessageLookupByLibrary.simpleMessage(
      "No reviews yet",
    ),
    "teacherPublicReviews": MessageLookupByLibrary.simpleMessage("reviews"),
    "teacherPublicReviewsTitle": MessageLookupByLibrary.simpleMessage(
      "Reviews",
    ),
    "teacherPublicStudents": MessageLookupByLibrary.simpleMessage("students"),
    "teacherPublicYears": m695,
    "teacherQuestionAcceptedAnswers": MessageLookupByLibrary.simpleMessage(
      "Accepted answers",
    ),
    "teacherQuestionAddAnswer": MessageLookupByLibrary.simpleMessage(
      "Add answer",
    ),
    "teacherQuestionAnswer": m696,
    "teacherQuestionAnswersRequired": MessageLookupByLibrary.simpleMessage(
      "Fill in all answers",
    ),
    "teacherQuestionAtLeastOneCorrect": MessageLookupByLibrary.simpleMessage(
      "Select at least one correct answer",
    ),
    "teacherQuestionDeleteAnswer": m697,
    "teacherQuestionEssayNote": MessageLookupByLibrary.simpleMessage(
      "The backend doesn\'t support manual grading of essay questions in quizzes yet. Don\'t use this to promise manual grading.",
    ),
    "teacherQuestionExactlyOneCorrect": MessageLookupByLibrary.simpleMessage(
      "Select exactly one correct answer",
    ),
    "teacherQuestionExplanation": MessageLookupByLibrary.simpleMessage(
      "Answer explanation",
    ),
    "teacherQuestionField": MessageLookupByLibrary.simpleMessage("Question"),
    "teacherQuestionMarkCorrect": MessageLookupByLibrary.simpleMessage(
      "Mark the correct answers",
    ),
    "teacherQuestionPoints": MessageLookupByLibrary.simpleMessage("Points"),
    "teacherQuestionPointsPositive": MessageLookupByLibrary.simpleMessage(
      "Points must be greater than 0",
    ),
    "teacherQuestionTrueFalseTwo": MessageLookupByLibrary.simpleMessage(
      "True/false questions need two answers",
    ),
    "teacherQuestionTypeEssay": MessageLookupByLibrary.simpleMessage("Essay"),
    "teacherQuestionTypeField": MessageLookupByLibrary.simpleMessage(
      "Question type",
    ),
    "teacherQuestionTypeFillBlank": MessageLookupByLibrary.simpleMessage(
      "Fill in the blank",
    ),
    "teacherQuestionTypeMultiple": MessageLookupByLibrary.simpleMessage(
      "Multiple answers",
    ),
    "teacherQuestionTypeSingle": MessageLookupByLibrary.simpleMessage(
      "Single answer",
    ),
    "teacherQuestionTypeTrueFalse": MessageLookupByLibrary.simpleMessage(
      "True / False",
    ),
    "teacherQuizAddQuestion": MessageLookupByLibrary.simpleMessage(
      "Add question",
    ),
    "teacherQuizCreate": MessageLookupByLibrary.simpleMessage("Create quiz"),
    "teacherQuizDeleteQuestion": MessageLookupByLibrary.simpleMessage(
      "Delete question",
    ),
    "teacherQuizDeleteQuestionBody": MessageLookupByLibrary.simpleMessage(
      "The question and its answers will be removed from the quiz.",
    ),
    "teacherQuizDeleteQuestionTitle": MessageLookupByLibrary.simpleMessage(
      "Delete question?",
    ),
    "teacherQuizEditQuestion": MessageLookupByLibrary.simpleMessage(
      "Edit question",
    ),
    "teacherQuizEditSettings": MessageLookupByLibrary.simpleMessage(
      "Edit quiz settings",
    ),
    "teacherQuizEditorTitle": MessageLookupByLibrary.simpleMessage(
      "Build quiz",
    ),
    "teacherQuizExplanation": m698,
    "teacherQuizFieldAttempts": MessageLookupByLibrary.simpleMessage(
      "Maximum attempts",
    ),
    "teacherQuizFieldPass": MessageLookupByLibrary.simpleMessage(
      "Passing score (%)",
    ),
    "teacherQuizFieldTimeLimit": MessageLookupByLibrary.simpleMessage(
      "Time limit (minutes, optional)",
    ),
    "teacherQuizFieldTitle": MessageLookupByLibrary.simpleMessage("Quiz name"),
    "teacherQuizIntro": MessageLookupByLibrary.simpleMessage(
      "Create the settings first, then add questions. The quiz is only attached to the lesson content after you save on the previous screen.",
    ),
    "teacherQuizManageDelete": MessageLookupByLibrary.simpleMessage(
      "Delete quiz",
    ),
    "teacherQuizManageDeleteBody": MessageLookupByLibrary.simpleMessage(
      "The quiz will be removed from the lessons using it. This can\'t be undone.",
    ),
    "teacherQuizManageDeleteBodyAttempts": m699,
    "teacherQuizManageDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t delete",
    ),
    "teacherQuizManageDeleteHint": MessageLookupByLibrary.simpleMessage(
      "Removes it from lessons, attempts are lost",
    ),
    "teacherQuizManageDeleteTitle": m700,
    "teacherQuizManageDuplicate": MessageLookupByLibrary.simpleMessage(
      "Duplicate",
    ),
    "teacherQuizManageDuplicateFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t duplicate",
    ),
    "teacherQuizManageDuplicateHint": MessageLookupByLibrary.simpleMessage(
      "Create a copy to edit separately",
    ),
    "teacherQuizManageDuplicated": MessageLookupByLibrary.simpleMessage(
      "Copy created. You are now editing the copy.",
    ),
    "teacherQuizManageErrContest": MessageLookupByLibrary.simpleMessage(
      "This quiz is used by a contest that is pending review, published or cancelled.",
    ),
    "teacherQuizManageErrForbidden": MessageLookupByLibrary.simpleMessage(
      "Only the quiz creator, the course instructor or an admin can do this.",
    ),
    "teacherQuizManageErrLessonLocked": MessageLookupByLibrary.simpleMessage(
      "The lesson is locked, so the quiz can\'t be changed yet.",
    ),
    "teacherQuizManageErrPendingReview": MessageLookupByLibrary.simpleMessage(
      "The course is pending review. Withdraw the review request on the web and try again.",
    ),
    "teacherQuizManageMore": MessageLookupByLibrary.simpleMessage(
      "Quiz actions",
    ),
    "teacherQuizMinutesError": MessageLookupByLibrary.simpleMessage(
      "Enter minutes greater than 0",
    ),
    "teacherQuizNoQuestions": MessageLookupByLibrary.simpleMessage(
      "No questions yet. Students can\'t take this quiz.",
    ),
    "teacherQuizPick": MessageLookupByLibrary.simpleMessage("Choose this quiz"),
    "teacherQuizQuestionActions": MessageLookupByLibrary.simpleMessage(
      "Question actions",
    ),
    "teacherQuizQuestionMeta": m701,
    "teacherQuizSettingsTitle": MessageLookupByLibrary.simpleMessage(
      "Quiz settings",
    ),
    "teacherQuizShowCorrect": MessageLookupByLibrary.simpleMessage(
      "Show answers after submission",
    ),
    "teacherQuizShuffleAnswers": MessageLookupByLibrary.simpleMessage(
      "Shuffle answers",
    ),
    "teacherQuizShuffleQuestions": MessageLookupByLibrary.simpleMessage(
      "Shuffle questions",
    ),
    "teacherQuizSummary": m702,
    "teacherQuizUnlimited": MessageLookupByLibrary.simpleMessage("unlimited"),
    "teacherRange0To100": MessageLookupByLibrary.simpleMessage(
      "Enter 0 to 100",
    ),
    "teacherRange1To100": MessageLookupByLibrary.simpleMessage(
      "Enter 1 to 100",
    ),
    "teacherReminderBeforeList": m703,
    "teacherReminderEventAssignment": MessageLookupByLibrary.simpleMessage(
      "Assignment",
    ),
    "teacherReminderEventClass": MessageLookupByLibrary.simpleMessage(
      "Class session",
    ),
    "teacherReminderEventLivestream": MessageLookupByLibrary.simpleMessage(
      "Livestream",
    ),
    "teacherReminderEventQuiz": MessageLookupByLibrary.simpleMessage("Quiz"),
    "teacherReminderFooter": MessageLookupByLibrary.simpleMessage(
      "Reminders appear in the app\'s notification inbox. New times take effect in about 1 minute.",
    ),
    "teacherReminderGroupBeforeStart": MessageLookupByLibrary.simpleMessage(
      "Remind before start time",
    ),
    "teacherReminderGroupNotSent": MessageLookupByLibrary.simpleMessage(
      "Not sent yet",
    ),
    "teacherReminderNotSentHint": MessageLookupByLibrary.simpleMessage(
      "Settings are saved, but the system doesn\'t send this reminder yet",
    ),
    "teacherReminderOff": MessageLookupByLibrary.simpleMessage("Off"),
    "teacherReminderOffsetDays": m704,
    "teacherReminderOffsetHours": m705,
    "teacherReminderOffsetMinutes": m706,
    "teacherReminderPickBefore": MessageLookupByLibrary.simpleMessage(
      "Remind before",
    ),
    "teacherReminderSave": MessageLookupByLibrary.simpleMessage("Save"),
    "teacherReminderSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t save, previous settings restored",
    ),
    "teacherReminderSheetClass": MessageLookupByLibrary.simpleMessage(
      "Class session reminders",
    ),
    "teacherReminderSheetHint": MessageLookupByLibrary.simpleMessage(
      "Choose one or more times",
    ),
    "teacherReminderSheetLivestream": MessageLookupByLibrary.simpleMessage(
      "Livestream reminders",
    ),
    "teacherRemindersEmpty": MessageLookupByLibrary.simpleMessage(
      "No reminder settings from the server yet.",
    ),
    "teacherRemindersTitle": MessageLookupByLibrary.simpleMessage(
      "Schedule reminders",
    ),
    "teacherRequestApproved": MessageLookupByLibrary.simpleMessage("Approved"),
    "teacherRequestCancelled": MessageLookupByLibrary.simpleMessage(
      "Cancelled",
    ),
    "teacherRequestPending": MessageLookupByLibrary.simpleMessage("Pending"),
    "teacherRequestRejected": MessageLookupByLibrary.simpleMessage("Rejected"),
    "teacherResourceEmpty": MessageLookupByLibrary.simpleMessage(
      "No matching content. Go back to create new content.",
    ),
    "teacherResourceExerciseTitle": MessageLookupByLibrary.simpleMessage(
      "Coding exercise library",
    ),
    "teacherResourceQuestionCount": m707,
    "teacherResourceQuizTitle": MessageLookupByLibrary.simpleMessage(
      "Quizzes in lesson",
    ),
    "teacherReviewArchivedHint": MessageLookupByLibrary.simpleMessage(
      "The course is archived; content is read-only.",
    ),
    "teacherReviewDraftHint": MessageLookupByLibrary.simpleMessage(
      "Complete the details and curriculum before submitting. The course is published only after approval.",
    ),
    "teacherReviewPendingHint": MessageLookupByLibrary.simpleMessage(
      "The course is pending review. Withdraw the request if you need to edit.",
    ),
    "teacherReviewRejectionReason": m708,
    "teacherReviewSubmit": MessageLookupByLibrary.simpleMessage(
      "Check and submit for review",
    ),
    "teacherReviewTitle": MessageLookupByLibrary.simpleMessage("Review status"),
    "teacherReviewWithdraw": MessageLookupByLibrary.simpleMessage(
      "Withdraw review request",
    ),
    "teacherRoleAssistant": MessageLookupByLibrary.simpleMessage(
      "Teaching assistant",
    ),
    "teacherRoleConfirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "teacherRoleConfirmMessage": m709,
    "teacherRoleConfirmNoPrimary": m710,
    "teacherRoleConfirmTitle": m711,
    "teacherRoleForbidden": MessageLookupByLibrary.simpleMessage(
      "Only organization admins can change the primary teacher.",
    ),
    "teacherRoleMakePrimary": MessageLookupByLibrary.simpleMessage(
      "Make primary teacher",
    ),
    "teacherRoleMakePrimaryHint": m712,
    "teacherRolePersonalOnly": MessageLookupByLibrary.simpleMessage(
      "Personal classes cannot change the primary teacher.",
    ),
    "teacherRolePrimary": MessageLookupByLibrary.simpleMessage("Lead teacher"),
    "teacherRolePromoted": MessageLookupByLibrary.simpleMessage(
      "Primary teacher updated",
    ),
    "teacherRoleRemove": MessageLookupByLibrary.simpleMessage(
      "Remove from class",
    ),
    "teacherRoleSwitcherRetry": m713,
    "teacherSaveFailed": m714,
    "teacherSaving": MessageLookupByLibrary.simpleMessage("Saving…"),
    "teacherSchedAbsence": MessageLookupByLibrary.simpleMessage(
      "Absence requests",
    ),
    "teacherSchedAttendance": MessageLookupByLibrary.simpleMessage(
      "Attendance",
    ),
    "teacherSchedCancelMessage": MessageLookupByLibrary.simpleMessage(
      "Students and parents will see the session as cancelled.",
    ),
    "teacherSchedCancelSession": MessageLookupByLibrary.simpleMessage(
      "Cancel session",
    ),
    "teacherSchedCancelTitle": MessageLookupByLibrary.simpleMessage(
      "Cancel this session?",
    ),
    "teacherSchedCancelled": MessageLookupByLibrary.simpleMessage("Cancelled"),
    "teacherSchedClass": MessageLookupByLibrary.simpleMessage("Class"),
    "teacherSchedClassLives": MessageLookupByLibrary.simpleMessage(
      "Class live sessions",
    ),
    "teacherSchedConflict": MessageLookupByLibrary.simpleMessage("Overlap"),
    "teacherSchedContent": MessageLookupByLibrary.simpleMessage("Content"),
    "teacherSchedCreateLive": MessageLookupByLibrary.simpleMessage(
      "Schedule a live session",
    ),
    "teacherSchedDate": MessageLookupByLibrary.simpleMessage("Date"),
    "teacherSchedDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "teacherSchedDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "New sessions won\'t be created from this schedule any more.",
    ),
    "teacherSchedDeleteRecurring": MessageLookupByLibrary.simpleMessage(
      "Delete recurring schedule",
    ),
    "teacherSchedDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Delete this recurring schedule?",
    ),
    "teacherSchedDone": MessageLookupByLibrary.simpleMessage("Done"),
    "teacherSchedEditAttendance": MessageLookupByLibrary.simpleMessage(
      "Edit attendance",
    ),
    "teacherSchedEditSession": MessageLookupByLibrary.simpleMessage(
      "Edit session",
    ),
    "teacherSchedEmpty": MessageLookupByLibrary.simpleMessage("No sessions"),
    "teacherSchedEndAfterStart": MessageLookupByLibrary.simpleMessage(
      "End time must be after the start time.",
    ),
    "teacherSchedEndTime": MessageLookupByLibrary.simpleMessage("End"),
    "teacherSchedFutureOnly": MessageLookupByLibrary.simpleMessage(
      "Pick a time in the future.",
    ),
    "teacherSchedHeadcount": MessageLookupByLibrary.simpleMessage("Students"),
    "teacherSchedInProgress": MessageLookupByLibrary.simpleMessage(
      "In progress",
    ),
    "teacherSchedKeepSession": MessageLookupByLibrary.simpleMessage(
      "Keep session",
    ),
    "teacherSchedLiveBtn": MessageLookupByLibrary.simpleMessage("Live"),
    "teacherSchedLiveNewTitle": MessageLookupByLibrary.simpleMessage(
      "New live session",
    ),
    "teacherSchedLiveNotStarted": MessageLookupByLibrary.simpleMessage(
      "Not started",
    ),
    "teacherSchedLiveOfClass": MessageLookupByLibrary.simpleMessage(
      "Class live session",
    ),
    "teacherSchedLiveScheduled": MessageLookupByLibrary.simpleMessage(
      "Live session scheduled",
    ),
    "teacherSchedLiveTitleField": MessageLookupByLibrary.simpleMessage("Title"),
    "teacherSchedLocation": MessageLookupByLibrary.simpleMessage(
      "Location (optional)",
    ),
    "teacherSchedMore": MessageLookupByLibrary.simpleMessage("More"),
    "teacherSchedNewLive": MessageLookupByLibrary.simpleMessage("Live session"),
    "teacherSchedOnline": MessageLookupByLibrary.simpleMessage("Online"),
    "teacherSchedOpenLive": MessageLookupByLibrary.simpleMessage(
      "Open live session",
    ),
    "teacherSchedPickClass": MessageLookupByLibrary.simpleMessage(
      "Choose a class",
    ),
    "teacherSchedProjected": MessageLookupByLibrary.simpleMessage("Planned"),
    "teacherSchedReason": MessageLookupByLibrary.simpleMessage("Reason"),
    "teacherSchedRepeatWeekly": MessageLookupByLibrary.simpleMessage(
      "Repeats weekly",
    ),
    "teacherSchedRequestLeave": MessageLookupByLibrary.simpleMessage(
      "Request leave for this session",
    ),
    "teacherSchedRoom": MessageLookupByLibrary.simpleMessage("Room"),
    "teacherSchedRoomValue": m715,
    "teacherSchedSave": MessageLookupByLibrary.simpleMessage("Save"),
    "teacherSchedSaved": MessageLookupByLibrary.simpleMessage("Schedule saved"),
    "teacherSchedSchedule": MessageLookupByLibrary.simpleMessage("Schedule"),
    "teacherSchedSessionNo": m716,
    "teacherSchedStartNow": MessageLookupByLibrary.simpleMessage("Start now"),
    "teacherSchedStartTime": MessageLookupByLibrary.simpleMessage("Time"),
    "teacherSchedTime": MessageLookupByLibrary.simpleMessage("Time"),
    "teacherSchedTitle": MessageLookupByLibrary.simpleMessage("Session"),
    "teacherSchedTitleInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter at least 3 characters",
    ),
    "teacherSchedUpcoming": MessageLookupByLibrary.simpleMessage("Upcoming"),
    "teacherScheduleAllClasses": MessageLookupByLibrary.simpleMessage(
      "All classes",
    ),
    "teacherScheduleCheckRange": MessageLookupByLibrary.simpleMessage(
      "Check the end time and date range.",
    ),
    "teacherScheduleDaySummary": m717,
    "teacherScheduleDiscard": MessageLookupByLibrary.simpleMessage(
      "Discard changes",
    ),
    "teacherScheduleEmptyDay": MessageLookupByLibrary.simpleMessage(
      "No matching teaching sessions on this day.",
    ),
    "teacherScheduleEnd": MessageLookupByLibrary.simpleMessage("End"),
    "teacherScheduleFilterTitle": MessageLookupByLibrary.simpleMessage(
      "Filter by class",
    ),
    "teacherScheduleFriday": MessageLookupByLibrary.simpleMessage("Friday"),
    "teacherScheduleFromDate": MessageLookupByLibrary.simpleMessage(
      "From date",
    ),
    "teacherScheduleGenerate": MessageLookupByLibrary.simpleMessage(
      "Generate sessions",
    ),
    "teacherScheduleGenerateTitle": MessageLookupByLibrary.simpleMessage(
      "Generate sessions from recurring schedule",
    ),
    "teacherScheduleKeepEditing": MessageLookupByLibrary.simpleMessage(
      "Keep editing",
    ),
    "teacherScheduleMonday": MessageLookupByLibrary.simpleMessage("Monday"),
    "teacherScheduleMonth": MessageLookupByLibrary.simpleMessage("Month"),
    "teacherScheduleNext": MessageLookupByLibrary.simpleMessage("Next period"),
    "teacherScheduleNoLimit": MessageLookupByLibrary.simpleMessage("No limit"),
    "teacherScheduleNotes": MessageLookupByLibrary.simpleMessage("Notes"),
    "teacherScheduleOptions": MessageLookupByLibrary.simpleMessage(
      "Schedule options",
    ),
    "teacherSchedulePrevious": MessageLookupByLibrary.simpleMessage(
      "Previous period",
    ),
    "teacherScheduleReadOnly": MessageLookupByLibrary.simpleMessage(
      "This class is read-only or you don\'t have permission to edit the schedule.",
    ),
    "teacherScheduleRecurringTitle": MessageLookupByLibrary.simpleMessage(
      "Recurring teaching schedule",
    ),
    "teacherScheduleReload": MessageLookupByLibrary.simpleMessage("Reload"),
    "teacherScheduleReminders": MessageLookupByLibrary.simpleMessage(
      "Reminders",
    ),
    "teacherScheduleRequired": MessageLookupByLibrary.simpleMessage("Required"),
    "teacherScheduleRoom": MessageLookupByLibrary.simpleMessage("Room"),
    "teacherScheduleSaturday": MessageLookupByLibrary.simpleMessage("Saturday"),
    "teacherScheduleSave": MessageLookupByLibrary.simpleMessage(
      "Save schedule",
    ),
    "teacherScheduleSaveFailed": m718,
    "teacherScheduleSelectedClass": MessageLookupByLibrary.simpleMessage(
      "Selected class",
    ),
    "teacherScheduleSessionCount": m719,
    "teacherScheduleSessionDate": MessageLookupByLibrary.simpleMessage(
      "Session date",
    ),
    "teacherScheduleSessionInfoTitle": MessageLookupByLibrary.simpleMessage(
      "Session details",
    ),
    "teacherScheduleStart": MessageLookupByLibrary.simpleMessage("Start"),
    "teacherScheduleSunday": MessageLookupByLibrary.simpleMessage("Sunday"),
    "teacherScheduleThursday": MessageLookupByLibrary.simpleMessage("Thursday"),
    "teacherScheduleToDate": MessageLookupByLibrary.simpleMessage("To date"),
    "teacherScheduleToday": MessageLookupByLibrary.simpleMessage("Today"),
    "teacherScheduleTopic": MessageLookupByLibrary.simpleMessage("Topic"),
    "teacherScheduleTuesday": MessageLookupByLibrary.simpleMessage("Tuesday"),
    "teacherScheduleUnsavedMessage": MessageLookupByLibrary.simpleMessage(
      "Discard changes and go back?",
    ),
    "teacherScheduleUnsavedTitle": MessageLookupByLibrary.simpleMessage(
      "Unsaved schedule",
    ),
    "teacherScheduleWednesday": MessageLookupByLibrary.simpleMessage(
      "Wednesday",
    ),
    "teacherScheduleWeek": MessageLookupByLibrary.simpleMessage("Week"),
    "teacherScheduleWeekdayFri": MessageLookupByLibrary.simpleMessage("Fri"),
    "teacherScheduleWeekdayLabel": MessageLookupByLibrary.simpleMessage(
      "Day of week",
    ),
    "teacherScheduleWeekdayMon": MessageLookupByLibrary.simpleMessage("Mon"),
    "teacherScheduleWeekdaySat": MessageLookupByLibrary.simpleMessage("Sat"),
    "teacherScheduleWeekdaySun": MessageLookupByLibrary.simpleMessage("Sun"),
    "teacherScheduleWeekdayThu": MessageLookupByLibrary.simpleMessage("Thu"),
    "teacherScheduleWeekdayTue": MessageLookupByLibrary.simpleMessage("Tue"),
    "teacherScheduleWeekdayWed": MessageLookupByLibrary.simpleMessage("Wed"),
    "teacherScoreRange": m720,
    "teacherSend": MessageLookupByLibrary.simpleMessage("Send"),
    "teacherSessionArchived": MessageLookupByLibrary.simpleMessage(
      "This class is archived and is view-only.",
    ),
    "teacherSessionAttendance": MessageLookupByLibrary.simpleMessage(
      "Attendance",
    ),
    "teacherSessionCancel": MessageLookupByLibrary.simpleMessage(
      "Cancel session",
    ),
    "teacherSessionCancelReason": MessageLookupByLibrary.simpleMessage(
      "Cancellation reason",
    ),
    "teacherSessionCancelTitle": MessageLookupByLibrary.simpleMessage(
      "Cancel session?",
    ),
    "teacherSessionCancelledReason": m721,
    "teacherSessionClassLiveSessions": MessageLookupByLibrary.simpleMessage(
      "Class online sessions",
    ),
    "teacherSessionContent": MessageLookupByLibrary.simpleMessage(
      "Session content",
    ),
    "teacherSessionCreateForAttendance": MessageLookupByLibrary.simpleMessage(
      "Create session to take attendance",
    ),
    "teacherSessionDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Session details",
    ),
    "teacherSessionEdit": MessageLookupByLibrary.simpleMessage("Edit session"),
    "teacherSessionManage": MessageLookupByLibrary.simpleMessage(
      "Manage session",
    ),
    "teacherSessionNoReason": MessageLookupByLibrary.simpleMessage("None"),
    "teacherSessionOverdue": MessageLookupByLibrary.simpleMessage(
      "Overdue · Not started",
    ),
    "teacherSessionProjected": MessageLookupByLibrary.simpleMessage(
      "Planned · session not created",
    ),
    "teacherSessionProjectedSchedule": MessageLookupByLibrary.simpleMessage(
      "Planned schedule · session not created",
    ),
    "teacherSessionRoom": m722,
    "teacherSessionUpdateFailed": m723,
    "teacherSessionUpdating": MessageLookupByLibrary.simpleMessage("Updating…"),
    "teacherSessionViewClass": MessageLookupByLibrary.simpleMessage(
      "View class and students",
    ),
    "teacherSessionViewLiveRoom": MessageLookupByLibrary.simpleMessage(
      "View online classroom",
    ),
    "teacherSettingsCourseReview": MessageLookupByLibrary.simpleMessage(
      "Course review results",
    ),
    "teacherStartNowAction": MessageLookupByLibrary.simpleMessage("Teach now"),
    "teacherStartNowClassNotActive": MessageLookupByLibrary.simpleMessage(
      "This class is not active yet, so the room cannot be opened.",
    ),
    "teacherStartNowDuration": MessageLookupByLibrary.simpleMessage("Duration"),
    "teacherStartNowHours": m724,
    "teacherStartNowMinutes": m725,
    "teacherStartNowNoTeacher": MessageLookupByLibrary.simpleMessage(
      "This class has no teacher yet, so the room cannot be opened. Assign a teacher to the class.",
    ),
    "teacherStartNowOpenRoom": MessageLookupByLibrary.simpleMessage(
      "Join open room",
    ),
    "teacherStartNowOverlapTitle": MessageLookupByLibrary.simpleMessage(
      "Schedule conflict",
    ),
    "teacherStartNowRetry": MessageLookupByLibrary.simpleMessage("Try again"),
    "teacherStartNowRoomNotOpen": MessageLookupByLibrary.simpleMessage(
      "The session was created. Try again in a few seconds.",
    ),
    "teacherStartNowRoomNotOpenTitle": MessageLookupByLibrary.simpleMessage(
      "Room not open yet",
    ),
    "teacherStartNowSubmit": MessageLookupByLibrary.simpleMessage(
      "Start and join room",
    ),
    "teacherStartNowSubtitle": MessageLookupByLibrary.simpleMessage(
      "Create a session that starts now and open the class live room.",
    ),
    "teacherStartNowTooLate": MessageLookupByLibrary.simpleMessage(
      "It is too close to midnight to start a session now. Schedule it for tomorrow.",
    ),
    "teacherStartNowTopic": MessageLookupByLibrary.simpleMessage(
      "Topic (optional)",
    ),
    "teacherStartNowWindow": m726,
    "teacherStatsAllQuestions": MessageLookupByLibrary.simpleMessage(
      "All questions",
    ),
    "teacherStatsAttempts": MessageLookupByLibrary.simpleMessage("attempts"),
    "teacherStatsAvgMinutes": MessageLookupByLibrary.simpleMessage("min avg"),
    "teacherStatsAvgScore": MessageLookupByLibrary.simpleMessage("avg score"),
    "teacherStatsEmpty": MessageLookupByLibrary.simpleMessage(
      "No statistics yet",
    ),
    "teacherStatsFirstTry": m727,
    "teacherStatsJoined": MessageLookupByLibrary.simpleMessage("joined"),
    "teacherStatsMessages": MessageLookupByLibrary.simpleMessage("messages"),
    "teacherStatsMostWrong": MessageLookupByLibrary.simpleMessage(
      "Most missed",
    ),
    "teacherStatsNoCourse": MessageLookupByLibrary.simpleMessage(
      "No courses yet",
    ),
    "teacherStatsNoLesson": MessageLookupByLibrary.simpleMessage(
      "This course has no lessons",
    ),
    "teacherStatsNoLive": MessageLookupByLibrary.simpleMessage(
      "No live sessions yet",
    ),
    "teacherStatsNoMistakes": MessageLookupByLibrary.simpleMessage(
      "No frequently missed questions",
    ),
    "teacherStatsNoQuiz": MessageLookupByLibrary.simpleMessage(
      "No quizzes yet",
    ),
    "teacherStatsPassed": MessageLookupByLibrary.simpleMessage("passed"),
    "teacherStatsPeak": MessageLookupByLibrary.simpleMessage("at peak"),
    "teacherStatsPick": MessageLookupByLibrary.simpleMessage("Choose"),
    "teacherStatsPickCourse": MessageLookupByLibrary.simpleMessage(
      "Choose a course",
    ),
    "teacherStatsPickLesson": MessageLookupByLibrary.simpleMessage(
      "Choose a lesson",
    ),
    "teacherStatsQuestionAttempts": m728,
    "teacherStatsQuestionN": m729,
    "teacherStatsQuizTitle": MessageLookupByLibrary.simpleMessage(
      "Question statistics",
    ),
    "teacherStatsRewindHint": MessageLookupByLibrary.simpleMessage(
      "Explain more",
    ),
    "teacherStatsRewindTitle": MessageLookupByLibrary.simpleMessage(
      "Most rewound",
    ),
    "teacherStatsRewindTop": MessageLookupByLibrary.simpleMessage(
      "Rewound the most",
    ),
    "teacherStatsRewinds": MessageLookupByLibrary.simpleMessage("rewinds"),
    "teacherStatsTabLive": MessageLookupByLibrary.simpleMessage(
      "Live sessions",
    ),
    "teacherStatsTabQuiz": MessageLookupByLibrary.simpleMessage("Quizzes"),
    "teacherStatsTabVideo": MessageLookupByLibrary.simpleMessage("Video"),
    "teacherStatsTitle": MessageLookupByLibrary.simpleMessage("Statistics"),
    "teacherStatsWrongPct": m730,
    "teacherStatusActive": MessageLookupByLibrary.simpleMessage("Active"),
    "teacherStatusApproved": MessageLookupByLibrary.simpleMessage("Approved"),
    "teacherStatusArchived": MessageLookupByLibrary.simpleMessage("Archived"),
    "teacherStatusCancelled": MessageLookupByLibrary.simpleMessage("Cancelled"),
    "teacherStatusCompleted": MessageLookupByLibrary.simpleMessage("Completed"),
    "teacherStatusDraft": MessageLookupByLibrary.simpleMessage("Draft"),
    "teacherStatusInProgress": MessageLookupByLibrary.simpleMessage(
      "In progress",
    ),
    "teacherStatusPending": MessageLookupByLibrary.simpleMessage("Pending"),
    "teacherStatusRejected": MessageLookupByLibrary.simpleMessage("Rejected"),
    "teacherStatusScheduled": MessageLookupByLibrary.simpleMessage("Scheduled"),
    "teacherStudentActive": MessageLookupByLibrary.simpleMessage("Studying"),
    "teacherStudentClasses": MessageLookupByLibrary.simpleMessage("Classes"),
    "teacherStudentDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Student",
    ),
    "teacherStudentFallback": MessageLookupByLibrary.simpleMessage("Student"),
    "teacherStudentFallbackName": MessageLookupByLibrary.simpleMessage(
      "Student",
    ),
    "teacherStudentGradeAverage": MessageLookupByLibrary.simpleMessage(
      "Gradebook average",
    ),
    "teacherStudentGraduated": MessageLookupByLibrary.simpleMessage(
      "Completed",
    ),
    "teacherStudentJoinedClass": MessageLookupByLibrary.simpleMessage(
      "Joined class",
    ),
    "teacherStudentMessage": MessageLookupByLibrary.simpleMessage(
      "Message student",
    ),
    "teacherStudentParent": MessageLookupByLibrary.simpleMessage(
      "Parent contact",
    ),
    "teacherStudentsEmpty": MessageLookupByLibrary.simpleMessage(
      "No students yet",
    ),
    "teacherStudentsNoMatch": MessageLookupByLibrary.simpleMessage(
      "No matching students",
    ),
    "teacherStudentsSearch": MessageLookupByLibrary.simpleMessage(
      "Search students",
    ),
    "teacherStudentsTitle": MessageLookupByLibrary.simpleMessage("Students"),
    "teacherSubmissionAttempt": m731,
    "teacherSubmissionAttemptCount": m13,
    "teacherSubmissionBestScore": m14,
    "teacherSubmissionCode": MessageLookupByLibrary.simpleMessage("Code"),
    "teacherSubmissionCompile": MessageLookupByLibrary.simpleMessage(
      "Compile error",
    ),
    "teacherSubmissionDetail": m732,
    "teacherSubmissionEmpty": MessageLookupByLibrary.simpleMessage(
      "No submissions yet.",
    ),
    "teacherSubmissionGraded": MessageLookupByLibrary.simpleMessage("Graded"),
    "teacherSubmissionGrading": MessageLookupByLibrary.simpleMessage("Grading"),
    "teacherSubmissionHeader": m733,
    "teacherSubmissionHiddenTest": MessageLookupByLibrary.simpleMessage(
      "(hidden)",
    ),
    "teacherSubmissionLate": MessageLookupByLibrary.simpleMessage("Late"),
    "teacherSubmissionLateBy": MessageLookupByLibrary.simpleMessage("late"),
    "teacherSubmissionNoTests": MessageLookupByLibrary.simpleMessage(
      "No testcase results yet.",
    ),
    "teacherSubmissionPerAttempt": MessageLookupByLibrary.simpleMessage(
      "Each row is one attempt.",
    ),
    "teacherSubmissionPerStudent": m15,
    "teacherSubmissionPerStudentOf": m16,
    "teacherSubmissionReadOnlyTitle": MessageLookupByLibrary.simpleMessage(
      "Submission · Read only",
    ),
    "teacherSubmissionRunning": MessageLookupByLibrary.simpleMessage(
      "Running testcases",
    ),
    "teacherSubmissionScoreUnit": MessageLookupByLibrary.simpleMessage(
      "/100 points",
    ),
    "teacherSubmissionSummary": m734,
    "teacherSubmissionTestError": MessageLookupByLibrary.simpleMessage(
      "Runtime error",
    ),
    "teacherSubmissionTestFailed": MessageLookupByLibrary.simpleMessage(
      "Wrong",
    ),
    "teacherSubmissionTestPassed": MessageLookupByLibrary.simpleMessage(
      "Passed",
    ),
    "teacherSubmissionTestRunning": MessageLookupByLibrary.simpleMessage(
      "Running",
    ),
    "teacherSubmissionTestSkipped": MessageLookupByLibrary.simpleMessage(
      "Not run",
    ),
    "teacherSubmissionTestTimeout": MessageLookupByLibrary.simpleMessage(
      "Time limit",
    ),
    "teacherSubmissionUngraded": MessageLookupByLibrary.simpleMessage(
      "Ungraded",
    ),
    "teacherSubstituteBusy": MessageLookupByLibrary.simpleMessage(
      "Busy at this time",
    ),
    "teacherSubstituteNoResults": MessageLookupByLibrary.simpleMessage(
      "No matching teachers",
    ),
    "teacherSubstituteSearchHint": MessageLookupByLibrary.simpleMessage(
      "Search teachers",
    ),
    "teacherTagEmpty": MessageLookupByLibrary.simpleMessage(
      "No matching tags found.",
    ),
    "teacherTagSearch": MessageLookupByLibrary.simpleMessage("Search tags"),
    "teacherTagSelectedCount": m735,
    "teacherTeacherFallbackName": MessageLookupByLibrary.simpleMessage(
      "Teacher",
    ),
    "teacherTeachingProfile": MessageLookupByLibrary.simpleMessage(
      "Teaching profile",
    ),
    "teacherTestcase": MessageLookupByLibrary.simpleMessage("Test cases"),
    "teacherTestcaseAdd": MessageLookupByLibrary.simpleMessage("Add testcase"),
    "teacherTestcaseDelete": MessageLookupByLibrary.simpleMessage(
      "Delete testcase",
    ),
    "teacherTestcaseDeleteConfirm": MessageLookupByLibrary.simpleMessage(
      "Delete this testcase?",
    ),
    "teacherTestcaseEmpty": MessageLookupByLibrary.simpleMessage(
      "No testcases yet.",
    ),
    "teacherTestcaseExpected": MessageLookupByLibrary.simpleMessage(
      "Expected output",
    ),
    "teacherTestcaseFieldExpectedOutput": MessageLookupByLibrary.simpleMessage(
      "Expected output",
    ),
    "teacherTestcaseFieldHidden": MessageLookupByLibrary.simpleMessage(
      "Hidden from students",
    ),
    "teacherTestcaseFieldInput": MessageLookupByLibrary.simpleMessage("Input"),
    "teacherTestcaseHidden": MessageLookupByLibrary.simpleMessage("Hidden"),
    "teacherTestcaseHiddenFromStudents": MessageLookupByLibrary.simpleMessage(
      "Hidden from students",
    ),
    "teacherTestcaseHideField": MessageLookupByLibrary.simpleMessage(
      "Hide test case from students",
    ),
    "teacherTestcaseHideHint": MessageLookupByLibrary.simpleMessage(
      "Hidden test cases are still used for grading.",
    ),
    "teacherTestcaseImportMany": MessageLookupByLibrary.simpleMessage(
      "Import test cases",
    ),
    "teacherTestcaseImportTitle": MessageLookupByLibrary.simpleMessage(
      "Import test cases (JSON)",
    ),
    "teacherTestcaseInput": MessageLookupByLibrary.simpleMessage("Input"),
    "teacherTestcaseInputOutput": m736,
    "teacherTestcaseInvalid": MessageLookupByLibrary.simpleMessage(
      "Fill in Input/Output and choose true or false for hidden testcase.",
    ),
    "teacherTestcaseJsonField": MessageLookupByLibrary.simpleMessage(
      "Test case JSON array",
    ),
    "teacherTestcaseJsonInvalid": MessageLookupByLibrary.simpleMessage(
      "Invalid JSON; check input, expected_output, is_hidden and display_order",
    ),
    "teacherTestcaseNew": MessageLookupByLibrary.simpleMessage("New testcase"),
    "teacherTestcaseOutputNotProvided": MessageLookupByLibrary.simpleMessage(
      "Not provided",
    ),
    "teacherTestcasePublic": MessageLookupByLibrary.simpleMessage("Public"),
    "teacherTestcasePublicSample": MessageLookupByLibrary.simpleMessage(
      "Public sample",
    ),
    "teacherTestcaseTitle": m737,
    "teacherThresholdAbsent": MessageLookupByLibrary.simpleMessage(
      "Consecutive absences",
    ),
    "teacherThresholdAbsentValue": m738,
    "teacherThresholdAi": MessageLookupByLibrary.simpleMessage(
      "AI flags needs attention",
    ),
    "teacherThresholdAiHint": MessageLookupByLibrary.simpleMessage(
      "Based on session evaluations",
    ),
    "teacherThresholdFieldAbsent": MessageLookupByLibrary.simpleMessage(
      "Consecutive absent sessions",
    ),
    "teacherThresholdFieldDays": MessageLookupByLibrary.simpleMessage(
      "Days without studying",
    ),
    "teacherThresholdFieldMissed": MessageLookupByLibrary.simpleMessage(
      "Consecutive missed assignments",
    ),
    "teacherThresholdFieldPercent": MessageLookupByLibrary.simpleMessage(
      "Drop (%)",
    ),
    "teacherThresholdFieldWindow": MessageLookupByLibrary.simpleMessage(
      "Recent assignments",
    ),
    "teacherThresholdHintClass": MessageLookupByLibrary.simpleMessage(
      "Items without a class setting follow your defaults. \"Reset to default\" removes this class\'s settings.",
    ),
    "teacherThresholdHintStudent": MessageLookupByLibrary.simpleMessage(
      "Items without a student setting follow the class. \"Reset to default\" removes this student\'s settings.",
    ),
    "teacherThresholdHintTeacher": MessageLookupByLibrary.simpleMessage(
      "Applies to every class you teach, except classes with their own settings.",
    ),
    "teacherThresholdInactive": MessageLookupByLibrary.simpleMessage(
      "Not studying",
    ),
    "teacherThresholdInactiveValue": m739,
    "teacherThresholdInherited": MessageLookupByLibrary.simpleMessage(
      "inherited",
    ),
    "teacherThresholdInvalid": m740,
    "teacherThresholdMissed": MessageLookupByLibrary.simpleMessage(
      "Consecutive missed assignments",
    ),
    "teacherThresholdMissedValue": m741,
    "teacherThresholdNoClasses": MessageLookupByLibrary.simpleMessage(
      "You don\'t manage any class yet",
    ),
    "teacherThresholdNoParent": MessageLookupByLibrary.simpleMessage(
      "No parent linked",
    ),
    "teacherThresholdNoParentHint": MessageLookupByLibrary.simpleMessage(
      "Remind to link a parent",
    ),
    "teacherThresholdOwnClass": MessageLookupByLibrary.simpleMessage(
      "this class only",
    ),
    "teacherThresholdOwnStudent": MessageLookupByLibrary.simpleMessage(
      "this student only",
    ),
    "teacherThresholdPickStudent": MessageLookupByLibrary.simpleMessage(
      "Choose a student",
    ),
    "teacherThresholdRange": m742,
    "teacherThresholdReset": MessageLookupByLibrary.simpleMessage(
      "Reset to default",
    ),
    "teacherThresholdSave": MessageLookupByLibrary.simpleMessage("Save"),
    "teacherThresholdScoreDrop": MessageLookupByLibrary.simpleMessage(
      "Score drop",
    ),
    "teacherThresholdScoreDropValue": m743,
    "teacherThresholdsClass": MessageLookupByLibrary.simpleMessage("By class"),
    "teacherThresholdsMine": MessageLookupByLibrary.simpleMessage("Mine"),
    "teacherThresholdsStudent": MessageLookupByLibrary.simpleMessage("Student"),
    "teacherThresholdsTitle": MessageLookupByLibrary.simpleMessage(
      "Alert thresholds",
    ),
    "teacherTitleLength2": MessageLookupByLibrary.simpleMessage(
      "Enter 2 to 255 characters",
    ),
    "teacherTodoActionFinalize": MessageLookupByLibrary.simpleMessage(
      "Finalize",
    ),
    "teacherTodoActionHandle": MessageLookupByLibrary.simpleMessage("Handle"),
    "teacherTodoActionRegrade": MessageLookupByLibrary.simpleMessage("Regrade"),
    "teacherTodoActionRemind": MessageLookupByLibrary.simpleMessage("Remind"),
    "teacherTodoActionView": MessageLookupByLibrary.simpleMessage("View"),
    "teacherTodoAwaiting": MessageLookupByLibrary.simpleMessage(
      "Awaiting finalization",
    ),
    "teacherTodoAwaitingSub": m744,
    "teacherTodoDraft": MessageLookupByLibrary.simpleMessage(
      "draft, not published",
    ),
    "teacherTodoDue": m745,
    "teacherTodoDueSoon": MessageLookupByLibrary.simpleMessage(
      "Due within 48 hours",
    ),
    "teacherTodoEmptyText": MessageLookupByLibrary.simpleMessage(
      "Assignments in your classes are graded, finalized and on schedule.",
    ),
    "teacherTodoEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Nothing left to do",
    ),
    "teacherTodoExtApprove": MessageLookupByLibrary.simpleMessage("Approve"),
    "teacherTodoExtApproved": MessageLookupByLibrary.simpleMessage(
      "Extension approved",
    ),
    "teacherTodoExtNote": MessageLookupByLibrary.simpleMessage(
      "Note to the student (optional)",
    ),
    "teacherTodoExtReason": m746,
    "teacherTodoExtReject": MessageLookupByLibrary.simpleMessage("Reject"),
    "teacherTodoExtRejected": MessageLookupByLibrary.simpleMessage(
      "Extension rejected",
    ),
    "teacherTodoExtSheetMessage": m747,
    "teacherTodoExtSheetTitle": MessageLookupByLibrary.simpleMessage(
      "Extension request",
    ),
    "teacherTodoExtensionTitle": m748,
    "teacherTodoExtensions": MessageLookupByLibrary.simpleMessage(
      "Extension requests",
    ),
    "teacherTodoFinalizeConfirm": MessageLookupByLibrary.simpleMessage(
      "Finalize",
    ),
    "teacherTodoFinalizeDone": m749,
    "teacherTodoFinalizeKept": m750,
    "teacherTodoFinalizeModeAccepted": MessageLookupByLibrary.simpleMessage(
      "Fully passed",
    ),
    "teacherTodoFinalizeModeAuto": MessageLookupByLibrary.simpleMessage(
      "All auto-graded",
    ),
    "teacherTodoFinalizeNone": MessageLookupByLibrary.simpleMessage(
      "Nothing can be finalized in this mode.",
    ),
    "teacherTodoFinalizePreview": m751,
    "teacherTodoFinalizeSkipped": m752,
    "teacherTodoFinalizeTitle": MessageLookupByLibrary.simpleMessage(
      "Finalize grades",
    ),
    "teacherTodoJudgeErrorSub": m753,
    "teacherTodoManualSub": m754,
    "teacherTodoMissingSub": m755,
    "teacherTodoMore": m756,
    "teacherTodoOverdue": MessageLookupByLibrary.simpleMessage(
      "Overdue with missing work",
    ),
    "teacherTodoRegradeDone": m757,
    "teacherTodoRegradeFinalized": m758,
    "teacherTodoRegradeQueued": MessageLookupByLibrary.simpleMessage(
      "Grading will run in a few minutes.",
    ),
    "teacherTodoRemindDone": m759,
    "teacherTodoRemindSkipped": m760,
    "teacherTodoScheduled": m761,
    "teacherTodoScopeMe": MessageLookupByLibrary.simpleMessage("Mine"),
    "teacherTodoScopeOrg": MessageLookupByLibrary.simpleMessage(
      "Whole organization",
    ),
    "teacherTodoStuck": MessageLookupByLibrary.simpleMessage(
      "Stuck or failed grading",
    ),
    "teacherTodoStuckSub": m762,
    "teacherTodoSubmittedSub": m763,
    "teacherTodoSumAwaiting": m764,
    "teacherTodoSumExtensions": m765,
    "teacherTodoSumOverdue": m766,
    "teacherTodoSumStuck": m767,
    "teacherTodoTitle": MessageLookupByLibrary.simpleMessage(
      "Assignment to-do",
    ),
    "teacherTodoUnpublished": MessageLookupByLibrary.simpleMessage(
      "Drafts and scheduled",
    ),
    "teacherToolClearTime": MessageLookupByLibrary.simpleMessage("Clear time"),
    "teacherVideoCancelSession": MessageLookupByLibrary.simpleMessage(
      "Cancel upload session",
    ),
    "teacherVideoCheckStatus": MessageLookupByLibrary.simpleMessage(
      "Check processing",
    ),
    "teacherVideoCourseLabel": MessageLookupByLibrary.simpleMessage("Course"),
    "teacherVideoFailed": MessageLookupByLibrary.simpleMessage(
      "Video processing failed. You can request reprocessing.",
    ),
    "teacherVideoIncomplete": MessageLookupByLibrary.simpleMessage(
      "Incomplete upload sessions",
    ),
    "teacherVideoIntro": MessageLookupByLibrary.simpleMessage(
      "Videos belong to personal courses. Interrupted sessions can be resumed with the exact original file.",
    ),
    "teacherVideoNoIncomplete": MessageLookupByLibrary.simpleMessage(
      "No unfinished upload sessions.",
    ),
    "teacherVideoPause": MessageLookupByLibrary.simpleMessage("Pause"),
    "teacherVideoPick": MessageLookupByLibrary.simpleMessage("Choose video"),
    "teacherVideoProcessing": MessageLookupByLibrary.simpleMessage(
      "Upload complete; the server is processing it. It can only be played once processing finishes.",
    ),
    "teacherVideoProgress": m768,
    "teacherVideoReady": MessageLookupByLibrary.simpleMessage(
      "The video is ready.",
    ),
    "teacherVideoReprocess": MessageLookupByLibrary.simpleMessage(
      "Request reprocessing",
    ),
    "teacherVideoResume": MessageLookupByLibrary.simpleMessage("Resume upload"),
    "teacherVideoStart": MessageLookupByLibrary.simpleMessage("Start upload"),
    "teacherVideoStatusAborted": MessageLookupByLibrary.simpleMessage(
      "Cancelled",
    ),
    "teacherVideoStatusInitialized": MessageLookupByLibrary.simpleMessage(
      "Not started",
    ),
    "teacherVideoStatusUploading": m17,
    "teacherVideoTitle": MessageLookupByLibrary.simpleMessage(
      "Upload lecture video",
    ),
    "teacherVideoUseThis": MessageLookupByLibrary.simpleMessage(
      "Use this video",
    ),
    "teacherWalletAccountHolder": MessageLookupByLibrary.simpleMessage(
      "Account holder name",
    ),
    "teacherWalletAccountNumber": MessageLookupByLibrary.simpleMessage(
      "Account number",
    ),
    "teacherWalletAvailableBalance": MessageLookupByLibrary.simpleMessage(
      "Available balance",
    ),
    "teacherWalletBankChangeNote": MessageLookupByLibrary.simpleMessage(
      "Changing your bank doesn\'t change the payout details of requests already sent.",
    ),
    "teacherWalletBankFillAll": MessageLookupByLibrary.simpleMessage(
      "Fill in all bank details.",
    ),
    "teacherWalletBankName": MessageLookupByLibrary.simpleMessage("Bank"),
    "teacherWalletBankTitle": MessageLookupByLibrary.simpleMessage(
      "Bank account",
    ),
    "teacherWalletBuyerLabel": MessageLookupByLibrary.simpleMessage("Buyer"),
    "teacherWalletCancelConfirm": m769,
    "teacherWalletCancelFailed": m770,
    "teacherWalletCancelRequest": MessageLookupByLibrary.simpleMessage(
      "Cancel request",
    ),
    "teacherWalletCancelShort": MessageLookupByLibrary.simpleMessage("Cancel"),
    "teacherWalletCancelled": MessageLookupByLibrary.simpleMessage(
      "Request cancelled",
    ),
    "teacherWalletCourseLabel": MessageLookupByLibrary.simpleMessage("Course"),
    "teacherWalletDetailAccount": m771,
    "teacherWalletDetailAmount": m772,
    "teacherWalletDetailBank": m773,
    "teacherWalletDetailBuyer": m774,
    "teacherWalletDetailCourse": m775,
    "teacherWalletDetailHolder": m776,
    "teacherWalletDetailOrder": m777,
    "teacherWalletDetailReason": m778,
    "teacherWalletDetailStatus": m779,
    "teacherWalletDetailTime": m780,
    "teacherWalletDetailTitle": MessageLookupByLibrary.simpleMessage("Details"),
    "teacherWalletDetailTransferId": m781,
    "teacherWalletDirIn": MessageLookupByLibrary.simpleMessage("Income"),
    "teacherWalletFeeBackLine": m782,
    "teacherWalletFeeLine": m783,
    "teacherWalletFilterAll": MessageLookupByLibrary.simpleMessage("All"),
    "teacherWalletFilterIncome": MessageLookupByLibrary.simpleMessage("Income"),
    "teacherWalletGrossNote": MessageLookupByLibrary.simpleMessage(
      "Amounts are sale prices before the platform fee; your balance is net of the fee.",
    ),
    "teacherWalletGrossPrice": MessageLookupByLibrary.simpleMessage(
      "Sale price (before platform fee)",
    ),
    "teacherWalletHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "History",
    ),
    "teacherWalletIncomeKind": MessageLookupByLibrary.simpleMessage(
      "Course income",
    ),
    "teacherWalletKeep": MessageLookupByLibrary.simpleMessage("Keep"),
    "teacherWalletNoAccountNumber": MessageLookupByLibrary.simpleMessage(
      "No account number yet",
    ),
    "teacherWalletNoBank": MessageLookupByLibrary.simpleMessage("No bank yet"),
    "teacherWalletNoPending": MessageLookupByLibrary.simpleMessage(
      "No pending orders",
    ),
    "teacherWalletNoPendingMessage": MessageLookupByLibrary.simpleMessage(
      "Orders not yet paid show here.",
    ),
    "teacherWalletNoTransactions": MessageLookupByLibrary.simpleMessage(
      "No transactions yet",
    ),
    "teacherWalletNoTransactionsMessage": MessageLookupByLibrary.simpleMessage(
      "Course transactions will be updated as they occur.",
    ),
    "teacherWalletNoWithdrawals": MessageLookupByLibrary.simpleMessage(
      "No withdrawal requests yet",
    ),
    "teacherWalletNoWithdrawalsMessage": MessageLookupByLibrary.simpleMessage(
      "Withdrawal requests and their progress will appear here.",
    ),
    "teacherWalletOrderLabel": MessageLookupByLibrary.simpleMessage("Order"),
    "teacherWalletOrderNotCompleted": MessageLookupByLibrary.simpleMessage(
      "Not completed",
    ),
    "teacherWalletOrderOn": m784,
    "teacherWalletPendingNote": MessageLookupByLibrary.simpleMessage(
      "Not yet added to your balance.",
    ),
    "teacherWalletPendingWithdrawal": MessageLookupByLibrary.simpleMessage(
      "Processing",
    ),
    "teacherWalletProcessedAt": MessageLookupByLibrary.simpleMessage(
      "Processed at",
    ),
    "teacherWalletReasonLabel": MessageLookupByLibrary.simpleMessage(
      "Rejection reason",
    ),
    "teacherWalletRefund": MessageLookupByLibrary.simpleMessage("Refunds"),
    "teacherWalletSentAt": MessageLookupByLibrary.simpleMessage("Sent at"),
    "teacherWalletStatusApproved": MessageLookupByLibrary.simpleMessage(
      "Approved",
    ),
    "teacherWalletStatusCancelled": MessageLookupByLibrary.simpleMessage(
      "Cancelled",
    ),
    "teacherWalletStatusCompleted": MessageLookupByLibrary.simpleMessage(
      "Transferred",
    ),
    "teacherWalletStatusPending": MessageLookupByLibrary.simpleMessage(
      "Pending",
    ),
    "teacherWalletStatusProcessing": MessageLookupByLibrary.simpleMessage(
      "Verifying",
    ),
    "teacherWalletStatusRejected": MessageLookupByLibrary.simpleMessage(
      "Rejected",
    ),
    "teacherWalletTabPending": MessageLookupByLibrary.simpleMessage("Pending"),
    "teacherWalletTabPendingCount": m785,
    "teacherWalletTabTransactions": MessageLookupByLibrary.simpleMessage(
      "Transactions",
    ),
    "teacherWalletTabWithdrawals": MessageLookupByLibrary.simpleMessage(
      "Withdrawals",
    ),
    "teacherWalletTimeLabel": MessageLookupByLibrary.simpleMessage("Time"),
    "teacherWalletTotalEarnings": MessageLookupByLibrary.simpleMessage(
      "Total earnings",
    ),
    "teacherWalletTotalPaidOut": MessageLookupByLibrary.simpleMessage(
      "Paid out",
    ),
    "teacherWalletTransactionsTitle": MessageLookupByLibrary.simpleMessage(
      "Personal transactions",
    ),
    "teacherWalletTransferIdLabel": MessageLookupByLibrary.simpleMessage(
      "Transfer ID",
    ),
    "teacherWalletUpdateBank": MessageLookupByLibrary.simpleMessage(
      "Update bank",
    ),
    "teacherWalletWithdrawTo": m786,
    "teacherWalletWithdrawalKind": MessageLookupByLibrary.simpleMessage(
      "Withdrawal",
    ),
    "teacherWeekdayNumber": m787,
    "teacherWeekdaySunday": MessageLookupByLibrary.simpleMessage("Sunday"),
    "teacherWithdrawAmountInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a whole amount greater than 0.",
    ),
    "teacherWithdrawAmountLabel": MessageLookupByLibrary.simpleMessage(
      "Amount (VND)",
    ),
    "teacherWithdrawBankIncomplete": MessageLookupByLibrary.simpleMessage(
      "Please complete your bank account details.",
    ),
    "teacherWithdrawBelowMinimum": MessageLookupByLibrary.simpleMessage(
      "The amount is below the minimum withdrawal.",
    ),
    "teacherWithdrawConfirm": m788,
    "teacherWithdrawInsufficient": MessageLookupByLibrary.simpleMessage(
      "Insufficient available balance.",
    ),
    "teacherWithdrawNotConfirmed": MessageLookupByLibrary.simpleMessage(
      "Submission not confirmed.",
    ),
    "teacherWithdrawOpenRequest": MessageLookupByLibrary.simpleMessage(
      "A request is being processed. Check your history.",
    ),
    "teacherWithdrawReviewSend": MessageLookupByLibrary.simpleMessage(
      "Review and send",
    ),
    "teacherWithdrawTitle": MessageLookupByLibrary.simpleMessage(
      "Withdrawal request",
    ),
    "teacherWithdrawUncertain": MessageLookupByLibrary.simpleMessage(
      "It\'s unclear whether the request was recorded. Check your history and balance; don\'t resend the request in this session.",
    ),
    "teacherWithdrawUncertainResend": MessageLookupByLibrary.simpleMessage(
      "The previous submission result is unclear. Close the form and check your history; don\'t resend.",
    ),
    "teacherWorkplaceErrorHint": MessageLookupByLibrary.simpleMessage(
      "You can still manage your personal info, switch roles or sign out in Account.",
    ),
    "teacherWorkplaceLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load workplace.",
    ),
    "teacherWorkplacePersonal": MessageLookupByLibrary.simpleMessage(
      "Personal",
    ),
    "teacherWorkplaceReselect": MessageLookupByLibrary.simpleMessage(
      "Choose workplace again",
    ),
    "teacherWorkplaceScopeHint": MessageLookupByLibrary.simpleMessage(
      "Classes and schedules follow your workplace. Courses and earnings always stay personal.",
    ),
    "teacherWorkplaceSearchLabel": MessageLookupByLibrary.simpleMessage(
      "Search organizations",
    ),
    "teacherWorkplaceSwitchFailed": m789,
    "teacherWorkplaceTitle": MessageLookupByLibrary.simpleMessage("Workplace"),
    "teacherWorkplaceWithLabel": m790,
    "termsOfService": MessageLookupByLibrary.simpleMessage("Terms of Service"),
    "themeTitle": MessageLookupByLibrary.simpleMessage("Theme"),
    "thisDevice": MessageLookupByLibrary.simpleMessage("This device"),
    "thisMonth": MessageLookupByLibrary.simpleMessage("this month"),
    "thrustSeaLevelLabel": MessageLookupByLibrary.simpleMessage(
      "Thrust (Sea Level)",
    ),
    "toggleVisibility": MessageLookupByLibrary.simpleMessage(
      "Toggle section visibility",
    ),
    "tons": MessageLookupByLibrary.simpleMessage("tons"),
    "totalEarnings": MessageLookupByLibrary.simpleMessage("Total Earnings"),
    "trackLive": MessageLookupByLibrary.simpleMessage("Track Live"),
    "transparentButtonTitle": MessageLookupByLibrary.simpleMessage(
      "Transparent",
    ),
    "tryAgainButton": MessageLookupByLibrary.simpleMessage("Try Again"),
    "type": MessageLookupByLibrary.simpleMessage("Type"),
    "typeLabel": MessageLookupByLibrary.simpleMessage("Type"),
    "unitDays": MessageLookupByLibrary.simpleMessage("days"),
    "unitKph": MessageLookupByLibrary.simpleMessage("km/h"),
    "unknown": MessageLookupByLibrary.simpleMessage("Unknown"),
    "unknownDevice": MessageLookupByLibrary.simpleMessage("Unknown device"),
    "unlink": MessageLookupByLibrary.simpleMessage("Unlink"),
    "unlinkAccount": m791,
    "unlinkAccountContent": m792,
    "unlinkedAccount": m793,
    "updatePersonalDetails": MessageLookupByLibrary.simpleMessage(
      "Update your personal details",
    ),
    "updateSuccess": MessageLookupByLibrary.simpleMessage(
      "Updated successfully",
    ),
    "usernameHint": MessageLookupByLibrary.simpleMessage("Enter username"),
    "usernameLabel": MessageLookupByLibrary.simpleMessage("Username"),
    "verified": MessageLookupByLibrary.simpleMessage("Verified"),
    "verifyButton": MessageLookupByLibrary.simpleMessage("Verify"),
    "version": m794,
    "versionLabel": MessageLookupByLibrary.simpleMessage("Version"),
    "videoLoadError": MessageLookupByLibrary.simpleMessage("Cannot load video"),
    "viewAll": MessageLookupByLibrary.simpleMessage("View All"),
    "viewAsOthers": MessageLookupByLibrary.simpleMessage(
      "View portfolio as others see it",
    ),
    "viewCertificate": MessageLookupByLibrary.simpleMessage("View Certificate"),
    "viewCertificateButton": MessageLookupByLibrary.simpleMessage(
      "View Certificate",
    ),
    "viewInstructorPage": MessageLookupByLibrary.simpleMessage(
      "View instructor page",
    ),
    "viewPortfolio": MessageLookupByLibrary.simpleMessage("View Portfolio"),
    "watchVideo": MessageLookupByLibrary.simpleMessage("Watch Video"),
    "websiteHint": MessageLookupByLibrary.simpleMessage("E.g: yourname.design"),
    "websiteLabel": MessageLookupByLibrary.simpleMessage("Website"),
    "whereYouLoggedIn": MessageLookupByLibrary.simpleMessage(
      "Where you\'re logged in",
    ),
    "wikipedia": MessageLookupByLibrary.simpleMessage("Wikipedia"),
    "xpPoints": MessageLookupByLibrary.simpleMessage("XP Points"),
    "yearsExperience": MessageLookupByLibrary.simpleMessage("Years experience"),
    "yourAccount": MessageLookupByLibrary.simpleMessage("Your account"),
    "yourCertificates": MessageLookupByLibrary.simpleMessage(
      "Your Certificates",
    ),
  };
}
