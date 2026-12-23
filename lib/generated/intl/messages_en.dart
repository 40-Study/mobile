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

  static String m0(absences, sessions, percent) =>
      "This class: ${absences}/${sessions} sessions missed (${percent}%)";

  static String m1(count) => "This class: ${count} absences in a row";

  static String m2(month, count) =>
      "Month ${month}: this will be absence number ${count}";

  static String m3(name) => "${name} has missed quite a few sessions";

  static String m4(minutes) =>
      "Code sent to your email, valid for ${minutes} min.";

  static String m5(id) => "Account ID: ${id}";

  static String m6(role) => "Added role ${role}";

  static String m7(count) =>
      "${Intl.plural(count, one: '1 day', other: '${count} days')} ago";

  static String m8(count) => "${count} h ago";

  static String m9(count) => "${count} min ago";

  static String m10(provider) => "Couldn\'t sign in with ${provider}";

  static String m11(provider) =>
      "Signing in with ${provider} is only available in production";

  static String m12(time) => "Expires in ${time}";

  static String m13(role) => "Added role ${role}";

  static String m14(field) => "Please enter ${field}";

  static String m15(earned, total) => "${earned} / ${total} badges earned";

  static String m16(provider) => "Cannot link with ${provider}";

  static String m17(provider) => "Cannot login with ${provider}";

  static String m18(error) => "Certificate issue error: ${error}";

  static String m19(count) => "${count} certificates earned";

  static String m20(role) => "Continue with ${role}";

  static String m21(courses, students) =>
      "${courses} courses • ${students} students";

  static String m22(count) => "${count} days learned";

  static String m23(message) => "Error: ${message}";

  static String m24(rate) => "${rate}% completed";

  static String m25(duration) => "${duration} minutes";

  static String m26(points) => "${points} points";

  static String m27(name, time) => "${name} IN CLASS · until ${time}";

  static String m28(task, child) => "${task} (${child})";

  static String m29(count, items) => "${count} more: ${items}";

  static String m30(time) => "IN PROGRESS · until ${time}";

  static String m31(date) => "Joined ${date}";

  static String m32(percent) => "passes at ${percent}% of tests";

  static String m33(verdict, passed, total, percent) =>
      "${verdict} · ${passed}/${total} tests (${percent}%)";

  static String m34(count) => "${count} lessons";

  static String m35(time) => "Resume from ${time}";

  static String m36(percent) => "Watched ${percent}%";

  static String m37(completed, total) =>
      "You have completed ${completed} / ${total} lessons";

  static String m38(provider) =>
      "Linking ${provider} is only available in production";

  static String m39(provider) => "Link with ${provider}";

  static String m40(name) =>
      "${name} has no readable text. Use a text PDF, DOCX or paste the content.";

  static String m41(count, time) =>
      "Following ${count} lecture segments (up to ${time})";

  static String m42(count) => "Given to AI · ${count} characters";

  static String m43(name, count) => "${name} · ${count} characters";

  static String m44(count) => "${count} / 12,000 characters";

  static String m45(count, time) => "${count} segments (up to ${time})";

  static String m46(count) => "${count} minutes";

  static String m47(email) => "Enter the OTP sent to ${email}";

  static String m48(count) =>
      "${Intl.plural(count, zero: 'No linked children', one: '1 linked child', other: '${count} linked children')}";

  static String m49(max) => "Up to ${max} characters";

  static String m50(name) => "Asking about ${name}";

  static String m51(name) => "Ask about ${name}\'s learning";

  static String m52(name) => "Ask the assistant about ${name}";

  static String m53(name) => "Checking ${name}\'s scores and homework…";

  static String m54(scope) =>
      "Only ${scope} assignments could be checked; there may be overdue ones not shown";

  static String m55(count) => "the first ${count}";

  static String m56(status, date) => "${status}, ${date}";

  static String m57(count) => "Sent requests (${count})";

  static String m58(attended, total) =>
      "${attended}/${total} sessions attended";

  static String m59(orderNumber) =>
      "Order ${orderNumber} will be cancelled. You can buy again later.";

  static String m60(date) => "from ${date}";

  static String m61(count) => "${count} seats left";

  static String m62(code) => "Code ${code}";

  static String m63(name) => "Buying for ${name}";

  static String m64(count) => "Choose a class for ${count} course(s)";

  static String m65(date) => "Ordered by parent · ${date}";

  static String m66(count, max) => "Selected courses (${count}/${max})";

  static String m67(count) => "Total of ${count} course(s)";

  static String m68(count) => "All ${count} children";

  static String m69(name) => "${name} hasn\'t joined any class yet.";

  static String m70(score) => "Quiz score: ${score}";

  static String m71(name, percent) => "${name} is learning · ${percent}%";

  static String m72(name) => "${name} has an order awaiting payment.";

  static String m73(late, early) => "${late} / ${early} min";

  static String m74(time) => "Saved ${time}";

  static String m75(max) => "Message is at most ${max} characters.";

  static String m76(count) => "${count} sessions reviewed";

  static String m77(className) => "Absent: ${className}";

  static String m78(count) => "Your children have ${count} sessions today";

  static String m79(greeting) => "${greeting}, Family!";

  static String m80(greeting, name) => "${greeting}, ${name}!";

  static String m81(count) => "To do (${count})";

  static String m82(amount) => "Tuition ${amount}";

  static String m83(count) => "See all (${count})";

  static String m84(done, total) => "${done}/${total} sessions";

  static String m85(name) =>
      "${name} is finishing homework on time. Great job!";

  static String m86(count) =>
      "${Intl.plural(count, one: '1 day left', other: '${count} days left')}";

  static String m87(date) => "Due ${date}";

  static String m88(name) => "${name} currently has no homework to complete.";

  static String m89(date) => "Expired ${date}";

  static String m90(count) =>
      "${Intl.plural(count, one: '1 hour left', other: '${count} hours left')}";

  static String m91(date) => "Last submitted ${date}";

  static String m92(count) =>
      "Overdue by ${Intl.plural(count, one: '1 day', other: '${count} days')}";

  static String m93(scope) =>
      "${scope} The list isn\'t fully loaded; filter counts only include loaded assignments.";

  static String m94(count) => "Showing the first ${count} assignments.";

  static String m95(loaded, total) => "Showing ${loaded}/${total} assignments.";

  static String m96(count) => "Submissions: ${count}";

  static String m97(date) => "DUE ${date}";

  static String m98(passed, total) => "${passed}/${total} test cases passed";

  static String m99(value) => "Previous: ${value}";

  static String m100(days) => "${days}-day streak";

  static String m101(count) => "${count} submitted";

  static String m102(label) => "${label} (unavailable)";

  static String m103(count) => "${count} awaiting review";

  static String m104(count) => "${count} not submitted";

  static String m105(count) => "${count} overdue";

  static String m106(count) => "${count} to submit";

  static String m107(count) =>
      "${Intl.plural(count, one: '1 class', other: '${count} classes')}";

  static String m108(count) => "${count} new comments this week";

  static String m109(count) => "${count} nearly overdue";

  static String m110(email) =>
      "The request sent to ${email} will be cancelled.";

  static String m111(date) => "Cancelled ${date}";

  static String m112(time) =>
      "Your child recently declined or removed the link. You can send a new request after ${time}.";

  static String m113(max) => "Message can be at most ${max} characters.";

  static String m114(date) => "Sent ${date} · waiting for your child";

  static String m115(date) => "Declined ${date}";

  static String m116(count) => "${count} recent sessions";

  static String m117(error) => "Error: ${error}";

  static String m118(name) =>
      "Material ${name} has no download link yet (unavailable).";

  static String m119(room) => "Room ${room}";

  static String m120(date) => "From ${date}";

  static String m121(room) => "Room ${room}";

  static String m122(date) => "Until ${date}";

  static String m123(reason) => "Reason: ${reason}";

  static String m124(note) => "Teacher\'s note: ${note}";

  static String m125(time) => "Sent at ${time}";

  static String m126(time) => "Checked in at ${time}";

  static String m127(minutes) => "${minutes} min late";

  static String m128(max) => "Reason must be at most ${max} characters.";

  static String m129(number) => "Session ${number}";

  static String m130(source) => "Source: ${source}";

  static String m131(time) => "Updated ${time}";

  static String m132(value) => "${value}/100";

  static String m133(hours, minutes) => "${hours} h ${minutes} min";

  static String m134(minutes) => "${minutes} min";

  static String m135(number) => "Order ${number}";

  static String m136(count) =>
      "${Intl.plural(count, one: '1 day left', other: '${count} days left')}";

  static String m137(count) =>
      "${Intl.plural(count, one: '1 hour left', other: '${count} hours left')}";

  static String m138(relationship) => "invites you to be their ${relationship}";

  static String m139(name) =>
      "Decline the invitation from ${name}? They can invite you again later.";

  static String m140(course, child) => "${course} (child: ${child})";

  static String m141(value) => "${value}B";

  static String m142(amount) => "Pay ${amount}";

  static String m143(value) => "${value}M";

  static String m144(value) => "${value}k";

  static String m145(name, date) => "Created by ${name} · ${date}";

  static String m146(name) => "${name} has not turned on Tuition access.";

  static String m147(time) => "Held until ${time}";

  static String m148(month) => "Month ${month}";

  static String m149(month) => "M${month}";

  static String m150(date) => "Ordered by child · ${date}";

  static String m151(label) => "${label} copied";

  static String m152(label) => "Copy ${label}";

  static String m153(time) => "Expires in ${time}";

  static String m154(seconds) =>
      "No transfer yet. The app will check again in ${seconds} s.";

  static String m155(date) => "linked since ${date}";

  static String m156(items) => "can see ${items}";

  static String m157(loaded, total) =>
      "Among ${loaded}/${total} loaded courses: ";

  static String m158(name) => "${name} isn\'t tracking any courses yet.";

  static String m159(loaded, total) => "Showing ${loaded}/${total} courses.";

  static String m160(studying, completed) =>
      "${studying} in progress · ${completed} completed";

  static String m161(name) => "No course recommendations for ${name} yet";

  static String m162(count) =>
      "${Intl.plural(count, one: '1 lesson', other: '${count} lessons')}";

  static String m163(hours, minutes) => "${hours} h ${minutes} min";

  static String m164(minutes) => "${minutes} min";

  static String m165(name) =>
      "${name} is no longer in this session, so its recording can\'t be opened.";

  static String m166(part) => "Part ${part}";

  static String m167(name, homework) =>
      "${name}, remember to finish ${homework}!";

  static String m168(weekday, date) => "${weekday} ${date}";

  static String m169(rate) => "Attendance ${rate}%";

  static String m170(subject) => "Topic: ${subject}";

  static String m171(name) => "Message ${name}";

  static String m172(name, subject, time, date, room, teacher) =>
      "${name}\'s schedule:\n• Subject: ${subject}\n• Time: ${time} on ${date}\n• Room: ${room}\n• Teacher: ${teacher}";

  static String m173(name) =>
      "You will no longer follow ${name}\'s schedule, progress and tuition. To link again you need to send a new request and your child must confirm.";

  static String m174(title) => "Delete \"${title}\"?";

  static String m175(value) => "reminder ${value} before";

  static String m176(count) =>
      "${Intl.plural(count, one: '1 day', other: '${count} days')}";

  static String m177(count) => "${count} h";

  static String m178(count) => "${count} min";

  static String m179(seconds) => "Resend in ${seconds}";

  static String m180(title) => "Open: ${title}";

  static String m181(start, end) => "${start} – ${end}";

  static String m182(time) => "Checked in ${time}";

  static String m183(reason) =>
      "Couldn\'t load notification settings. ${reason}";

  static String m184(session) =>
      "${session}. The teacher will no longer see this request.";

  static String m185(max) => "Reason can be at most ${max} characters";

  static String m186(name) => "Parent (${name})";

  static String m187(count) =>
      "${Intl.plural(count, one: '1 badge', other: '${count} badges')}";

  static String m188(count) =>
      "${Intl.plural(count, one: '1 badge unlocked', other: '${count} badges unlocked')}";

  static String m189(number) => "Lesson ${number}";

  static String m190(level) => "Level ${level}";

  static String m191(level) => "Level ${level}";

  static String m192(percent, level) =>
      "${percent}% of level ${level} completed";

  static String m193(level) => "Progress to level ${level}";

  static String m194(hours) => "${hours} h";

  static String m195(count) =>
      "${Intl.plural(count, one: '1 lesson', other: '${count} lessons')}";

  static String m196(count) =>
      "${Intl.plural(count, one: '1 day', other: '${count} days')}";

  static String m197(count) =>
      "${Intl.plural(count, one: '1-day learning streak', other: '${count}-day learning streak')}";

  static String m198(minutes) => "Total study time: ${minutes} min";

  static String m199(xp) => "${xp} XP earned";

  static String m200(xp) => "${xp} XP";

  static String m201(name) => "Messaged ${name}";

  static String m202(title) => "Asking about: ${title}";

  static String m203(seconds) =>
      "You\'re sending too fast. Try again in ${Intl.plural(seconds, one: '1 second', other: '${seconds} seconds')}.";

  static String m204(count) =>
      "${Intl.plural(count, one: '1 course', other: '${count} courses')}";

  static String m205(count) => "All (${count})";

  static String m206(count) => "Completed (${count})";

  static String m207(count) => "In progress (${count})";

  static String m208(count) =>
      "${Intl.plural(count, one: '1 day left', other: '${count} days left')}";

  static String m209(date) => "Due ${date}";

  static String m210(score, max) => "Score ${score}/${max}";

  static String m211(time) => "Submitted on the web at ${time}";

  static String m212(label, count) => "${label} (${count})";

  static String m213(count) =>
      "${Intl.plural(count, one: '1 session', other: '${count} sessions')}";

  static String m214(count) =>
      "${Intl.plural(count, one: '1 minute late', other: '${count} minutes late')}";

  static String m215(count) =>
      "${count} courses will be removed from the cart.";

  static String m216(count) => "Choose a class for ${count} course(s)";

  static String m217(count) => "Cart (${count})";

  static String m218(count) => "Cart, ${count} courses";

  static String m219(count) => "Total · ${count} courses";

  static String m220(date) => "Issued on: ${date}";

  static String m221(name) => "Instructor: ${name}";

  static String m222(count) =>
      "${Intl.plural(count, one: '1 certificate issued', other: '${count} certificates issued')}";

  static String m223(name) => "Class ${name}";

  static String m224(amount) => "Applied: ${amount} off";

  static String m225(amount) => "Minimum order ${amount}";

  static String m226(date) => "from ${date}";

  static String m227(count) => "${count} seats left";

  static String m228(course, count) => "${course} · ${count} open classes";

  static String m229(time) => "Submitted at ${time}";

  static String m230(time) => "Saved ${time}";

  static String m231(time) => "Due ${time}";

  static String m232(seconds) =>
      "Run limit reached. Try again in ${seconds} s.";

  static String m233(time) => "Submission ${time}";

  static String m234(percent) => "late −${percent}%";

  static String m235(passed, total) => "${passed}/${total} tests";

  static String m236(key) => "Insert ${key}";

  static String m237(language) => "This exercise no longer allows ${language}.";

  static String m238(percent) => "Late −${percent}%";

  static String m239(time, memory) => "Limit ${time} s · ${memory} MB";

  static String m240(ms) => "${ms} ms";

  static String m241(score) => "${score} pts";

  static String m242(language, time) => "${language} · submitted ${time}";

  static String m243(time, count) =>
      "${time} left and ${count} problems not submitted. You can\'t submit after finishing.";

  static String m244(time) =>
      "${time} left. You can\'t submit after finishing.";

  static String m245(difficulty, points, time, memory) =>
      "${difficulty} · ${points} pts · ${time} s · ${memory} MB";

  static String m246(n) => "Sample ${n}";

  static String m247(passed, total) =>
      "Run · ${passed}/${total} samples correct";

  static String m248(n) => "Test ${n}";

  static String m249(amount) => "+${amount} bonus coins";

  static String m250(percent) => "−${percent}%";

  static String m251(amount, name) => "Gift ${amount} coins to ${name}?";

  static String m252(name) => "${name} has received the coins.";

  static String m253(amount) => "Gifted ${amount} coins";

  static String m254(balance) => "Not enough coins, balance ${balance}";

  static String m255(balance, left) =>
      "Balance ${balance} · ${left} left after gifting";

  static String m256(amount) => "Gift ${amount} coins";

  static String m257(coins, bonus) => "${coins} + ${bonus} coins";

  static String m258(amount) => "Balance: ${amount} coins";

  static String m259(title, amount) => "Redeem ${title} for ${amount} coins?";

  static String m260(amount) => "${amount} coins";

  static String m261(date) => "Today · ${date}";

  static String m262(answered, total) => "Answered ${answered}/${total}";

  static String m263(time) => "Answers will be published at ${time}.";

  static String m264(number) => "Certificate no. ${number}";

  static String m265(code) => "Code: ${code}";

  static String m266(date) => "Issued: ${date}";

  static String m267(percent) => "Certificate for scores from ${percent}";

  static String m268(number) => "Certificate no.: ${number}";

  static String m269(rank) => "Rank ${rank}";

  static String m270(title) => "Course: ${title}";

  static String m271(minutes) =>
      "${Intl.plural(minutes, one: '1 minute', other: '${minutes} minutes')}";

  static String m272(time) => "Ends: ${time}";

  static String m273(reason) => "Could not join: ${reason}";

  static String m274(name) => "View ${name}\'s profile";

  static String m275(count) =>
      "${Intl.plural(count, one: '1 participant', other: '${count} participants')}";

  static String m276(count, max) => "${count}/${max} participants";

  static String m277(points) => "${points} pts";

  static String m278(rank) => "Rank ${rank}";

  static String m279(from, to) => "Rank ${from}–${to}";

  static String m280(name) => "Voucher: ${name}";

  static String m281(count) =>
      "${Intl.plural(count, one: '1 question', other: '${count} questions')}";

  static String m282(index) => "Question ${index}";

  static String m283(time) =>
      "You are registered. The contest starts at ${time}.";

  static String m284(answers) => "Accepted answers: ${answers}";

  static String m285(text) => "Explanation: ${text}";

  static String m286(answer) => "Your answer: ${answer}";

  static String m287(score, total) => "Score from server: ${score}/${total}";

  static String m288(time) => "Starts: ${time}";

  static String m289(answered, total) =>
      "You answered ${answered}/${total} questions. You cannot change answers after submitting.";

  static String m290(reason) =>
      "Submission failed, your answers are kept. ${reason}";

  static String m291(time) => "Submitted at ${time}";

  static String m292(date) => "until ${date}";

  static String m293(category, instructor) => "${category} • ${instructor}";

  static String m294(lessons, sections) =>
      "${Intl.plural(sections, one: '1 section', other: '${sections} sections')} • ${Intl.plural(lessons, one: '1 lesson', other: '${lessons} lessons')}";

  static String m295(count, label) =>
      "${Intl.plural(count, one: '1 student', other: '${label} students')}";

  static String m296(count) => "Comments (${count})";

  static String m297(count) =>
      "${Intl.plural(count, one: '1 comment', other: '${count} comments')}";

  static String m298(max) => "Title must be at most ${max} characters";

  static String m299(min) => "Title must be at least ${min} characters";

  static String m300(late, early) => "${late} min / ${early} min";

  static String m301(count) => "${count} min";

  static String m302(active, total) => "${active}/${total} min";

  static String m303(index) => "EX ${index}";

  static String m304(count) => "Exercises (${count})";

  static String m305(completed, total) => "${completed}/${total} passed";

  static String m306(points) => "${points} pts";

  static String m307(minutes) => "${minutes}m";

  static String m308(date) => "Approved until ${date}";

  static String m309(date) => "Current due date: ${date}";

  static String m310(until, sent) => "Until ${until} · sent ${sent}";

  static String m311(note) => "\"${note}\" · You can request again.";

  static String m312(date) =>
      "Date of birth your parent entered: ${date}. Accepting replaces the date on your profile; if it\'s wrong, decline.";

  static String m313(name) =>
      "Are you sure you want to unlink from ${name}? The parent will no longer be able to follow your learning progress.";

  static String m314(name) =>
      "${name} will be removed from your friends, can\'t send you requests and won\'t appear in your searches.";

  static String m315(count) =>
      "${Intl.plural(count, one: '1 day', other: '${count} days')}";

  static String m316(count) =>
      "${Intl.plural(count, one: '1 hour', other: '${count} hours')}";

  static String m317(count) =>
      "${Intl.plural(count, one: '1 minute', other: '${count} minutes')}";

  static String m318(count) =>
      "${Intl.plural(count, one: '1 second', other: '${count} seconds')}";

  static String m319(time) =>
      "You can\'t send this person a request right now. Try again in ${time}";

  static String m320(count) =>
      "${Intl.plural(count, one: '1 friend request', other: '${count} friend requests')}";

  static String m321(count) => "Type at least ${count} characters to search";

  static String m322(name) => "You and ${name} will no longer be friends.";

  static String m323(count) => "Friends (${count})";

  static String m324(count) => "Requests (${count})";

  static String m325(done, total) => "Completed ${done}/${total}";

  static String m326(day, month) => "Goals for ${day}/${month}";

  static String m327(done, total) => "Done ${done}/${total}";

  static String m328(name) => "Graded by ${name}";

  static String m329(score, maxScore) => "${score}/${maxScore}";

  static String m330(name) => "${name} will become a member of the group.";

  static String m331(name) => "${name} will be removed and cannot join again.";

  static String m332(name) =>
      "Your request to join \"${name}\" will be withdrawn. You can send a new one later.";

  static String m333(name) => "Type \"${name}\" to delete";

  static String m334(max) => "Up to ${max} people per invite";

  static String m335(name, reason) => "${name}: ${reason}";

  static String m336(count) => "Invite (${count})";

  static String m337(count) => "Added ${count} to the group";

  static String m338(name) =>
      "You will no longer see messages and activity of \"${name}\".";

  static String m339(count) =>
      "The group already has ${Intl.plural(count, one: '1 member', other: '${count} members')}";

  static String m340(min, max) => "Must be between ${min} and ${max}";

  static String m341(count) =>
      "${Intl.plural(count, one: '1 member', other: '${count} members')}";

  static String m342(count, max) => "${count}/${max} members";

  static String m343(min, max) => "Name must be ${min}–${max} characters";

  static String m344(privacy) => "Privacy: ${privacy}";

  static String m345(name) => "The request from ${name} will be rejected.";

  static String m346(name) =>
      "${name} will be removed from the group and its chat.";

  static String m347(name) => "${name} will be able to join again.";

  static String m348(role) => "Your role: ${role}";

  static String m349(count) => "Notifications, ${count} unread";

  static String m350(email) =>
      "Could not open an email app. Please email ${email}.";

  static String m351(count) =>
      "${Intl.plural(count, one: '1 goal', other: '${count} goals')} left today";

  static String m352(name) => "Keep learning, ${name}!";

  static String m353(lesson) =>
      "Continue lesson ${lesson} in the course you\'re following.";

  static String m354(time) => "Next session · ${time}";

  static String m355(count) => "${count} sessions today";

  static String m356(count) =>
      "${Intl.plural(count, one: '1 task', other: '${count} tasks')} to do";

  static String m357(count) =>
      "${Intl.plural(count, one: '1 session today', other: '${count} sessions today')}";

  static String m358(count) =>
      "${Intl.plural(count, one: '1 course', other: '${count} courses')}";

  static String m359(name) => "Courses by ${name}";

  static String m360(hours, minutes) => "${hours}h ${minutes}m";

  static String m361(minutes) => "${minutes}m";

  static String m362(count) =>
      "${Intl.plural(count, one: '1 year of experience', other: '${count} years of experience')}";

  static String m363(date) => "Joined ${date}";

  static String m364(count) =>
      "${Intl.plural(count, one: '1 lesson', other: '${count} lessons')}";

  static String m365(amount) => "${amount} ₫";

  static String m366(count) =>
      "${Intl.plural(count, one: '(1 review)', other: '(${count} reviews)')}";

  static String m367(course) => "Course: ${course}";

  static String m368(count) =>
      "${Intl.plural(count, one: '1 student', other: '${count} students')}";

  static String m369(points) =>
      "${Intl.plural(points, one: '1 point', other: '${points} points')}";

  static String m370(points) =>
      "${Intl.plural(points, one: '1 point', other: '${points} points')}";

  static String m371(rank) => "Rank ${rank}";

  static String m372(count) =>
      "Do any one activity before midnight to keep your ${Intl.plural(count, one: '1-day', other: '${count}-day')} streak.";

  static String m373(day) => "${day}: studied";

  static String m374(day) => "${day}: not studied";

  static String m375(count) =>
      "Streak freezes apply to your coin-reward streak (currently ${count} days), not to the learning streak above.";

  static String m376(count) =>
      "You\'ve been away for ${Intl.plural(count, one: '1 day', other: '${count} days')}. A short lesson today starts a new streak.";

  static String m377(count) =>
      "Your ${Intl.plural(count, one: '1-day', other: '${count}-day')} streak is about to break";

  static String m378(count) => "Longest ${count}";

  static String m379(current, longest) =>
      "${current} days in a row, longest ${longest}";

  static String m380(count) =>
      "It\'s been ${Intl.plural(count, one: '1 day', other: '${count} days')} since you last studied. Pick up where you left off, 10 minutes is enough.";

  static String m381(activities) =>
      "Any of these: ${activities}. One is enough for the day.";

  static String m382(count) =>
      "${Intl.plural(count, one: '1 part', other: '${count} parts')}";

  static String m383(percent) => "Lesson progress: ${percent}%";

  static String m384(section, lesson) =>
      "Section ${section} • Lesson ${lesson}";

  static String m385(duration) => "Total duration: ${duration}";

  static String m386(count) =>
      "${Intl.plural(count, one: '1 lesson', other: '${count} lessons')}";

  static String m387(count) =>
      "${Intl.plural(count, one: '1 lesson', other: '${count} lessons')}";

  static String m388(index, title) => "Lesson ${index}. ${title}";

  static String m389(count) =>
      "Unfinished exercises: ${count}.\n\nAre you sure you want to go to the next lesson?";

  static String m390(count) =>
      "${Intl.plural(count, one: '1 sub-lesson', other: '${count} sub-lessons')}";

  static String m391(done, total) => "${done}/${total} lessons";

  static String m392(level, name) => "Level ${level} · ${name}";

  static String m393(max) => "Messages can be at most ${max} characters.";

  static String m394(count) =>
      "${Intl.plural(count, one: '1 other person in the room', other: '${count} other people in the room')}";

  static String m395(name) => "${name} (you)";

  static String m396(count) =>
      "${Intl.plural(count, one: '1 person in the room', other: '${count} people in the room')}";

  static String m397(time) => "Recording ${time}";

  static String m398(name) => "${name} · Screen";

  static String m399(count) => "${count} min";

  static String m400(name) => "Remove ${name}";

  static String m401(count) =>
      "${Intl.plural(count, one: '1 member', other: '${count} members')}";

  static String m402(name) => "${name} is typing…";

  static String m403(count) => "Messages, ${count} unread";

  static String m404(text) => "You: ${text}";

  static String m405(time) => "At ${time}";

  static String m406(count, max) => "${count}/${max}";

  static String m407(count) =>
      "${Intl.plural(count, one: '1 day ago', other: '${count} days ago')}";

  static String m408(count) => "Your notes (${count})";

  static String m409(count) =>
      "${Intl.plural(count, one: '1 hour ago', other: '${count} hours ago')}";

  static String m410(count) =>
      "${Intl.plural(count, one: '1 minute ago', other: '${count} minutes ago')}";

  static String m411(max) => "Notes can be at most ${max} characters.";

  static String m412(count) => "${count} d";

  static String m413(count) => "${count} h";

  static String m414(count) => "${count} min";

  static String m415(first, count) => "${first} + ${count} more";

  static String m416(code) => "Cancel order ${code}?";

  static String m417(coins) => "Buy ${coins} coins";

  static String m418(count) => "${count} courses";

  static String m419(code) => "Order ${code}";

  static String m420(time) => "Check again in ${time}";

  static String m421(coins) => "${coins} coins added to your wallet.";

  static String m422(time) => "Available again at ${time}";

  static String m423(remaining, limit) => "${remaining}/${limit} requests left";

  static String m424(time) => "Resets at ${time}";

  static String m425(max) => "At most ${max} characters";

  static String m426(section) => "Hide ${section}";

  static String m427(max) => "Limit of ${max} reached";

  static String m428(name) => "Remove ${name}";

  static String m429(section) => "Show ${section}";

  static String m430(date) => "Updated ${date}";

  static String m431(count) =>
      "${Intl.plural(count, one: '1 activity', other: '${count} activities')}";

  static String m432(date) => "Joined: ${date}";

  static String m433(progress, next) => "${progress}% to level ${next}";

  static String m434(level, progress) => "${level} (${progress}%)";

  static String m435(count) =>
      "${Intl.plural(count, one: '1 course', other: '${count} courses')}";

  static String m436(level) => "Level ${level}";

  static String m437(points) => "${points} points";

  static String m438(days) => "${days}-day streak";

  static String m439(day, minutes) => "${day}: ${minutes} min";

  static String m440(minutes) => "${minutes} min total";

  static String m441(count) =>
      "${Intl.plural(count, one: '1 attempt left', other: '${count} attempts left')}";

  static String m442(percent) => "+${percent}% above standard";

  static String m443(percent) => "${percent}% short";

  static String m444(percent) => "Passing (≥${percent}%)";

  static String m445(flagged) =>
      "You have ${flagged} question(s) flagged for review.\n\nAre you sure you want to submit now?";

  static String m446(count) =>
      "You have ${count} unanswered question(s).\n\nAre you sure you want to submit now?";

  static String m447(count, flagged) =>
      "You have ${count} unanswered question(s) and ${flagged} flagged for review.\n\nAre you sure you want to submit now?";

  static String m448(current, total, answered) =>
      "Question ${current}/${total} • Answered ${answered}/${total}";

  static String m449(minutes) => "${minutes} min";

  static String m450(seconds) => "${seconds} sec";

  static String m451(time) => "today ${time}";

  static String m452(count) => "Flagged (${count})";

  static String m453(percent) => "${percent}% correct";

  static String m454(days) => "${days}-day streak";

  static String m455(minutes) => "${minutes}m max";

  static String m456(count) =>
      "You have ${Intl.plural(count, one: '1 retake', other: '${count} retakes')} left • Review the lecture and try again to unlock";

  static String m457(seconds) => "${seconds}s/question";

  static String m458(answered, total) => "Questions (${answered}/${total})";

  static String m459(percent) => "Pass rate: ${percent}%";

  static String m460(answered, total) =>
      "Progress: ${answered}/${total} questions";

  static String m461(count) =>
      "${Intl.plural(count, one: '1 question', other: '${count} questions')}";

  static String m462(index) => "Question ${index}";

  static String m463(current, total) => "Question ${current} / ${total}";

  static String m464(percent) => "Score: ${percent}%";

  static String m465(percent) => "Score: ${percent}% • not synced";

  static String m466(count) => "Submit (${count} unanswered)";

  static String m467(date) => "Handled on ${date}";

  static String m468(type, date) => "${type} · sent ${date}";

  static String m469(count) =>
      "${Intl.plural(count, one: '1 review', other: '${count} reviews')}";

  static String m470(count) => "Helpful (${count})";

  static String m471(count) =>
      "${Intl.plural(count, one: '1 star', other: '${count} stars')}";

  static String m472(count) =>
      "${Intl.plural(count, one: '1 activity', other: '${count} activities')}";

  static String m473(count) =>
      "${Intl.plural(count, one: '1 day', other: '${count} days')} with classes";

  static String m474(month, year) => "Month ${month}/${year}";

  static String m475(name) => "Teacher: ${name}";

  static String m476(query) =>
      "No results for \"${query}\". Try another keyword.";

  static String m477(course) => "In ${course}";

  static String m478(count) =>
      "${Intl.plural(count, one: '1 lesson', other: '${count} lessons')}";

  static String m479(course) => "Opens the lesson containing it · ${course}";

  static String m480(rating) => "Learner rating: ${rating}";

  static String m481(count) =>
      "${Intl.plural(count, one: '1 result', other: '${count} results')}";

  static String m482(count) => "See all ${count} lessons";

  static String m483(count) => "See all ${count} quizzes";

  static String m484(lessons, minutes) =>
      "${Intl.plural(lessons, one: '1 lesson', other: '${lessons} lessons')} • ${minutes} min";

  static String m485(index, title) => "Section ${index}: ${title}";

  static String m486(number) => "Session ${number}";

  static String m487(price) => "Buy 1 freeze · ${price}";

  static String m488(days) => "Current streak · longest ${days} days";

  static String m489(amount) => "${amount} off";

  static String m490(date) => "Expires: ${date}";

  static String m491(date) => "Ends ${date}";

  static String m492(count) => "${count} left";

  static String m493(amount) => "max ${amount}";

  static String m494(amount) => "Orders from ${amount}";

  static String m495(count) => "Saved (${count})";

  static String m496(amount) => "${amount} points";

  static String m497(alt) => "[Image: ${alt}]";

  static String m498(lesson, minutes) => "Lesson ${lesson} · ${minutes} min";

  static String m499(index, title) => "Lesson ${index}. ${title}";

  static String m500(version, build) => "${version} (${build})";

  static String m501(earned, total) => "Unlocked ${earned}/${total} badges";

  static String m502(percent) => "${percent}% complete";

  static String m503(name, date) =>
      "${name} will be marked excused for ${date}.";

  static String m504(info) => "Certificates: ${info}";

  static String m505(reason) => "Reason: ${reason}";

  static String m506(count, max) => "Resubmitted ${count}/${max} times";

  static String m507(n) => "${n} years";

  static String m508(date) => "Due ${date}";

  static String m509(languages) => "Languages: ${languages}";

  static String m510(percent, days) => "−${percent}%/day · max ${days} days";

  static String m511(percent) => "Allowed · −${percent}%/day";

  static String m512(count) => "View submissions (${count})";

  static String m513(date) => "due ${date}";

  static String m514(count) => "All ${count}";

  static String m515(count) => "Marked ${count} students: Present";

  static String m516(count) => "${count} absent";

  static String m517(count) => "${count} excused";

  static String m518(count) => "${count} late";

  static String m519(count) => "${count} present";

  static String m520(count) => "Exceptions ${count}";

  static String m521(time) =>
      "Attendance opens when the session starts (${time})";

  static String m522(count) => "${count} students not marked";

  static String m523(name, status) => "${name}: ${status}. Tap to change";

  static String m524(count) =>
      "Applies to all ${count} students. Saved only when you tap Save.";

  static String m525(name) => "\"${name}\" will be removed from the lesson.";

  static String m526(count) => "Materials (${count})";

  static String m527(name) => "Note · ${name}";

  static String m528(error) =>
      "Couldn\'t confirm the save. Your edits are kept.\n${error}";

  static String m529(students, marked) =>
      "${students} students · ${marked} with status";

  static String m530(count) => "${count} pending";

  static String m531(date) => "Due ${date}";

  static String m532(count) => "Absent ${count}";

  static String m533(count) => "${count} absent";

  static String m534(count) => "Needs attention ${count}";

  static String m535(count) => "Excused ${count}";

  static String m536(count) => "${count} excused";

  static String m537(count) => "Late ${count}";

  static String m538(count) => "${count} late";

  static String m539(count) => "Missing ${count}";

  static String m540(present, total) => "${present}/${total} present";

  static String m541(absent, total) => "absent ${absent}/${total} sessions";

  static String m542(name) => "Attendance · ${name}";

  static String m543(count) =>
      "${Intl.plural(count, one: '1 student', other: '${count} students')}";

  static String m544(date) => "Enrollment date: ${date}";

  static String m545(status) => "Enrollment status: ${status}";

  static String m546(count) => "${count} columns";

  static String m547(date) => "joined ${date}";

  static String m548(month) => "M${month}";

  static String m549(time) => "Opens at ${time}";

  static String m550(count) => "${count} requests";

  static String m551(name) => "Remove ${name} from the class?";

  static String m552(className, number) => "${className} · Session ${number}";

  static String m553(number) => "Session ${number}";

  static String m554(date) => "Joined ${date}";

  static String m555(count) => "${count} students";

  static String m556(role) => "${role} · you";

  static String m557(workplace) =>
      "You have no accessible classes at ${workplace}.";

  static String m558(workplace) =>
      "You have no assigned classes at ${workplace}.";

  static String m559(name) => "Parent · ${name}";

  static String m560(type) => "Add ${type}";

  static String m561(type) => "Edit ${type}";

  static String m562(time) => "End: ${time}";

  static String m563(questions, minutes) =>
      "${questions} questions · ${minutes} minutes";

  static String m564(title, count) => "${title} (${count} questions)";

  static String m565(reason) => "Changes needed: ${reason}";

  static String m566(score) => "${score} points";

  static String m567(time) => "Start: ${time}";

  static String m568(status, count) =>
      "${status} · ${Intl.plural(count, one: '1 participant', other: '${count} participants')}";

  static String m569(lessons) => "Lessons without content:\n${lessons}";

  static String m570(count) =>
      "${Intl.plural(count, one: '1 lesson', other: '${count} lessons')}";

  static String m571(count) =>
      "${Intl.plural(count, one: '1 student', other: '${count} students')}";

  static String m572(page, total) => "Page ${page} · ${total} courses";

  static String m573(count) =>
      "${Intl.plural(count, one: '1 course', other: '${count} courses')} · Personal";

  static String m574(error) => "Couldn\'t delete: ${error}";

  static String m575(author, count) =>
      "${author} · ${Intl.plural(count, one: '1 reply', other: '${count} replies')}";

  static String m576(place) => "Teacher · ${place}";

  static String m577(amount) => "Minimum withdrawal ${amount}";

  static String m578(amount) => "Minimum withdrawal: ${amount}";

  static String m579(date) => "Sent ${date}";

  static String m580(amount) => "Withdraw ${amount}";

  static String m581(page, total) => "Page ${page} · ${total} students";

  static String m582(progress, date) =>
      "Progress ${progress}%\nEnrolled: ${date}";

  static String m583(field) =>
      "The field \"${field}\" is invalid. Please check and try again.";

  static String m584(count) => "${count} parent(s) alerted";

  static String m585(score) => "${score} pts";

  static String m586(count) => "See all ${count}";

  static String m587(index) => "Delete test case ${index}";

  static String m588(languages, seconds, memory) =>
      "${languages} · ${seconds} s/test case · ${memory} MB";

  static String m589(title) => "Delete \"${title}\"?";

  static String m590(number) => "Edit test ${number}";

  static String m591(count) => "${count} submissions · newest first";

  static String m592(name) => "Submission · ${name}";

  static String m593(passed, total) => "${passed}/${total} tests";

  static String m594(min, max) =>
      "Enter a whole number from ${min} to ${max} MB";

  static String m595(index, visibility) => "Test case ${index} · ${visibility}";

  static String m596(min, max) =>
      "Enter a whole number from ${min} to ${max} seconds";

  static String m597(field) => "${field} is invalid.";

  static String m598(date) => "Finalized: ${date}";

  static String m599(value) =>
      "Weighted average: ${value} (calculated, not editable)";

  static String m600(value) => "Avg ${value}";

  static String m601(value) => "GPA ${value}";

  static String m602(value) => "Edited manually · calculated: ${value}";

  static String m603(rank) => "Rank ${rank}";

  static String m604(field) => "Please enter ${field}";

  static String m605(created, skipped) =>
      "Created ${created} sessions; skipped ${skipped}";

  static String m606(name) => "Actions for column ${name}";

  static String m607(name) =>
      "Delete the configuration of column “${name}”? Students\' saved grades are kept. This doesn\'t delete grades or recalculate final results.";

  static String m608(name, max, weight) =>
      "${name} · /${max} · weight ${weight}";

  static String m609(type, weight) => "${type} · weight ${weight}";

  static String m610(max, weight) => "Max score ${max} · Weight ${weight}";

  static String m611(count) => "${count} columns are not fully entered.";

  static String m612(name, max) => "${name} · max ${max}";

  static String m613(feedback, weight, gradedBy, gradedAt) =>
      "${feedback}\nWeight ${weight} · ${gradedBy} · ${gradedAt}";

  static String m614(time) => "${time} · can\'t be edited";

  static String m615(max) => "Max ${max}";

  static String m616(count) => "Save grades (${count} errors)";

  static String m617(count) => "Save ${count} new grades";

  static String m618(count) => "${count} saved grades";

  static String m619(id, error) => "Student ${id}: ${error}";

  static String m620(types) => "Valid types: ${types}";

  static String m621(weight) => "weight ${weight}";

  static String m622(count) => "${count} absence requests";

  static String m623(name) => "Take attendance: ${name}";

  static String m624(count) => "${count} completed";

  static String m625(name) => "Hi ${name}";

  static String m626(count) =>
      "${Intl.plural(count, one: '1 session', other: '${count} sessions')}";

  static String m627(time) => "${time} session is over";

  static String m628(count) => "Teaching ${count} sessions today";

  static String m629(date) => "Due ${date}";

  static String m630(value) => "Weighted average ${value}";

  static String m631(date) => "joined ${date}";

  static String m632(date) => "last studied ${date}";

  static String m633(attendance, submission, score) =>
      "attendance ${attendance} · submitted ${submission} · avg ${score}";

  static String m634(number) => "Session ${number}";

  static String m635(count) => "Needs attention (${count})";

  static String m636(month) => "M${month}";

  static String m637(name) => "Substitute: ${name}";

  static String m638(note) => "Reviewer note: ${note}";

  static String m639(name) => "substitute: ${name}";

  static String m640(time) => "Reviewed at ${time}";

  static String m641(reason, name) => "${reason} · substitute: ${name}";

  static String m642(count) => "To review (${count})";

  static String m643(minutes) => "${minutes} min";

  static String m644(error) =>
      "Couldn\'t turn on the device. Check camera/microphone permissions. ${error}";

  static String m645(name) => "Live · ${name}";

  static String m646(time) => "Recording · ${time}";

  static String m647(name) => "\"${name}\" will be removed from this session.";

  static String m648(n) => "Part ${n}";

  static String m649(time) => "Scheduled: ${time}";

  static String m650(count) => "${count} attempts";

  static String m651(count) => "Draft created with ${count} test cases";

  static String m652(count) => "Pending (${count})";

  static String m653(name, date) => "${name} · until ${date}";

  static String m654(date) => "sent ${date}";

  static String m655(name) => "${name} requests an extension";

  static String m656(date) => "Extended until ${date}";

  static String m657(date) => "Extended until ${date}";

  static String m658(date) => "Extension requested until ${date} · pending";

  static String m659(count) => "Finalize ${count}";

  static String m660(count) => "Finalize ${count} grades";

  static String m661(count) => "Finalized ${count} grades";

  static String m662(count) => "Not submitted (${count})";

  static String m663(value) => "Many compile errors (${value}%).";

  static String m664(number, value) =>
      "Test ${number} fails in ${value}% of runs.";

  static String m665(value) => "Low pass rate (${value}%).";

  static String m666(count) =>
      "${count} finalized grades are not updated automatically; please review them.";

  static String m667(count) => "Queued ${count} submissions for regrading";

  static String m668(time) => "Can remind again after ${time}";

  static String m669(count) => "Remind ${count}";

  static String m670(count, time) =>
      "${count} students were just reminded; remind again after ${time}";

  static String m671(date) => "reminded ${date}";

  static String m672(count) => "Reminded ${count} students";

  static String m673(date) => "submitted ${date}";

  static String m674(failed, run) => "Failed ${failed}/${run} runs";

  static String m675(number) => "Test ${number}";

  static String m676(passed, total) => "${passed}/${total} tests";

  static String m677(count) => "Give zero to ${count} students?";

  static String m678(count) => "Gave zero to ${count} students";

  static String m679(name) =>
      "Delete “${name}” along with all its content. This can\'t be undone.";

  static String m680(name) =>
      "Delete “${name}” along with all its lessons and content. This can\'t be undone.";

  static String m681(sections, lessons) =>
      "${Intl.plural(sections, one: '1 chapter', other: '${sections} chapters')} · ${Intl.plural(lessons, one: '1 lesson', other: '${lessons} lessons')}";

  static String m682(page) => "Page ${page}";

  static String m683(page) => "Page ${page}";

  static String m684(page, total) => "Page ${page} / ${total}";

  static String m685(rating, count) => "${rating} ★ · ${count} students";

  static String m686(n) => "${n} years of experience";

  static String m687(index) => "Answer ${index}";

  static String m688(index) => "Delete answer ${index}";

  static String m689(text) => "Explanation: ${text}";

  static String m690(count) =>
      "The quiz will be removed from the lessons using it and students won\'t be able to review ${count} attempts anymore.";

  static String m691(title) => "Delete \"${title}\"?";

  static String m692(points, type) => "${points} points · ${type}";

  static String m693(pass, attempts) =>
      "Pass: ${pass}% · Up to ${attempts} attempts";

  static String m694(offsets) => "${offsets} before";

  static String m695(count) => "${count} day";

  static String m696(count) => "${count} hr";

  static String m697(count) => "${count} min";

  static String m698(count) =>
      "${Intl.plural(count, one: '1 question', other: '${count} questions')}";

  static String m699(reason) => "Rejection reason: ${reason}";

  static String m700(name, className) =>
      "${name} will become an assistant of ${className}.";

  static String m701(className) =>
      "This teacher will become the primary teacher of ${className}.";

  static String m702(name) => "Make ${name} the primary teacher?";

  static String m703(name) => "${name} will become an assistant";

  static String m704(message) => "${message} · Try again";

  static String m705(error) => "Couldn\'t save. ${error}";

  static String m706(room) => "Room ${room}";

  static String m707(n) => "Session ${n}";

  static String m708(count, date) =>
      "${Intl.plural(count, one: '1 teaching session', other: '${count} teaching sessions')} · ${date}";

  static String m709(error) => "Couldn\'t save. ${error}";

  static String m710(count) =>
      "${Intl.plural(count, one: '1 session', other: '${count} sessions')}";

  static String m711(max) => "Score must be between 0 and ${max}.";

  static String m712(reason) => "Cancellation reason: ${reason}";

  static String m713(room) => "Room: ${room}";

  static String m714(error) => "Couldn\'t update: ${error}";

  static String m715(count) => "${count} h";

  static String m716(count) => "${count} min";

  static String m717(start, end) =>
      "From ${start} to ${end} today. Students are notified when the room opens.";

  static String m718(pct) => "${pct}% right first try";

  static String m719(n) => "${n} answers";

  static String m720(n) => "Question ${n}";

  static String m721(pct) => "${pct}% wrong";

  static String m722(count) => "attempt ${count}";

  static String m723(count) => "${count} attempts";

  static String m724(score) => "best ${score}";

  static String m725(verdict, score, time, memory) =>
      "Result: ${verdict}\nScore: ${score}\nTime: ${time} · Memory: ${memory}";

  static String m726(count, date, language) =>
      "Attempt ${count} · ${date} · ${language}";

  static String m727(count) =>
      "One row per student, showing the latest attempt. ${count} students submitted.";

  static String m728(submitted, total) =>
      "One row per student, showing the latest attempt. ${submitted}/${total} students submitted.";

  static String m729(language, passed, total, createdAt) =>
      "${language} · ${passed}/${total} testcase\n${createdAt}";

  static String m730(count) =>
      "${Intl.plural(count, one: '1 tag', other: '${count} tags')} selected";

  static String m731(input, output) => "Input: ${input}\nOutput: ${output}";

  static String m732(number) => "Testcase ${number}";

  static String m733(count) => "From ${count} sessions";

  static String m734(days) => "${days} days";

  static String m735(min, max) => "Value must be between ${min} and ${max}.";

  static String m736(count) => "From ${count} assignments";

  static String m737(min, max) => "From ${min} to ${max}";

  static String m738(percent, window) =>
      "${percent}% over the last ${window} assignments";

  static String m739(count) => "${count} awaiting finalization";

  static String m740(date) => "due ${date}";

  static String m741(reason) => "Reason: ${reason}";

  static String m742(name, assignment, date) =>
      "${name} asks to extend ${assignment} until ${date}.";

  static String m743(name, date) => "${name} asks until ${date}";

  static String m744(count) => "Finalized grades for ${count} students";

  static String m745(count) => "${count} keep the manually entered grade";

  static String m746(count) => "${count} students will be finalized";

  static String m747(count) =>
      "${count} skipped (manual grading, not graded yet, not passed or already final)";

  static String m748(count) => "${count} grading errors";

  static String m749(count) => "${count} need manual grading";

  static String m750(count) => "${count} not submitted";

  static String m751(count) => "${count} more";

  static String m752(count) => "Queued ${count} submissions for regrading.";

  static String m753(count) =>
      "${count} finalized grades will not change; review them.";

  static String m754(count) => "Reminded ${count} students";

  static String m755(count) => "${count} skipped, reminded recently";

  static String m756(date) => "scheduled for ${date}";

  static String m757(count) => "${count} pending too long";

  static String m758(submitted, total) => "${submitted}/${total} submitted";

  static String m759(count) => "${count} awaiting finalization";

  static String m760(count) => "${count} extension requests";

  static String m761(count) => "${count} overdue";

  static String m762(count) => "${count} stuck grading";

  static String m763(percent) => "${percent}% uploaded";

  static String m764(percent) => "Paused at ${percent}%";

  static String m765(amount) => "Cancel the ${amount} withdrawal request?";

  static String m766(error) => "Couldn\'t cancel: ${error}";

  static String m767(digits) => "Account number: ••••${digits}";

  static String m768(value) => "Amount: ${value}";

  static String m769(value) => "Bank: ${value}";

  static String m770(value) => "Buyer: ${value}";

  static String m771(value) => "Course: ${value}";

  static String m772(value) => "Account holder: ${value}";

  static String m773(value) => "Order: ${value}";

  static String m774(value) => "Rejection reason: ${value}";

  static String m775(value) => "Status: ${value}";

  static String m776(value) => "Time: ${value}";

  static String m777(value) => "Transfer ID: ${value}";

  static String m778(amount) => "fee returned ${amount}";

  static String m779(amount) => "fee ${amount}";

  static String m780(order, date) => "Order ${order} · ${date}";

  static String m781(count) => "Pending (${count})";

  static String m782(bank) => "Withdraw to ${bank}";

  static String m783(number) => "Weekday ${number}";

  static String m784(amount, bank, account, holder) =>
      "Withdraw ${amount} to ${bank} · ${account}\nAccount holder: ${holder}?";

  static String m785(error) => "Couldn\'t switch workplace. ${error}";

  static String m786(label) => "Workplace · ${label}";

  static String m787(provider) => "Unlink ${provider}";

  static String m788(provider) =>
      "You will not be able to log in with ${provider} after unlinking. Are you sure?";

  static String m789(provider) => "Unlinked ${provider}";

  static String m790(version) => "Version ${version}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "aboutMascotCredit": MessageLookupByLibrary.simpleMessage(
      "Owly the owl mascot by charmotion (rive.app), used under CC BY 4.0.",
    ),
    "aboutSettingsItem": MessageLookupByLibrary.simpleMessage("About"),
    "aboutYourself": MessageLookupByLibrary.simpleMessage("About yourself"),
    "aboutYourselfHint": MessageLookupByLibrary.simpleMessage(
      "Write a few lines about you...",
    ),
    "absenceWarningClassRate": m0,
    "absenceWarningConsecutive": m1,
    "absenceWarningFooter": MessageLookupByLibrary.simpleMessage(
      "You can still send it; the teacher will see these numbers.",
    ),
    "absenceWarningMonthly": m2,
    "absenceWarningTitleChild": m3,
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
    "accountDeleteOtpSent": m4,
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
    "accountId": m5,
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
    "addRoleSuccess": m6,
    "addSkill": MessageLookupByLibrary.simpleMessage("Add skill"),
    "addToLinkedIn": MessageLookupByLibrary.simpleMessage("Add to\nLinkedIn"),
    "advanced": MessageLookupByLibrary.simpleMessage("Advanced"),
    "agreeToTerms": MessageLookupByLibrary.simpleMessage("I agree to the"),
    "all": MessageLookupByLibrary.simpleMessage("All"),
    "allBadges": MessageLookupByLibrary.simpleMessage("All Badges"),
    "alreadyHaveAccount": MessageLookupByLibrary.simpleMessage(
      "Already have an account?",
    ),
    "and": MessageLookupByLibrary.simpleMessage("and"),
    "appErrorMessage": MessageLookupByLibrary.simpleMessage(
      "This part of the screen could not be displayed. Please go back and try again.",
    ),
    "appErrorTitle": MessageLookupByLibrary.simpleMessage(
      "Something went wrong",
    ),
    "appTitle": MessageLookupByLibrary.simpleMessage("ForteX"),
    "appearanceTitle": MessageLookupByLibrary.simpleMessage("Appearance"),
    "apply": MessageLookupByLibrary.simpleMessage("Apply"),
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
    "authDeviceDaysAgo": m7,
    "authDeviceHoursAgo": m8,
    "authDeviceJustNow": MessageLookupByLibrary.simpleMessage("Just now"),
    "authDeviceMinutesAgo": m9,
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
    "authOAuthFailed": m10,
    "authOAuthProductionOnly": m11,
    "authOrgRoleUnsupported": MessageLookupByLibrary.simpleMessage(
      "Organization roles are not supported in the mobile app yet. Please use the web version or sign in again to choose another role.",
    ),
    "authOtpExpiresIn": m12,
    "authPhoneInvalidLength": MessageLookupByLibrary.simpleMessage(
      "Phone number must have 10-11 digits",
    ),
    "authRoleAdded": m13,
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
    "authValidatorFieldRequired": m14,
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
    "badgesEarned": m15,
    "basic": MessageLookupByLibrary.simpleMessage("Basic"),
    "bioHint": MessageLookupByLibrary.simpleMessage(
      "Tell us about yourself...",
    ),
    "bioLabel": MessageLookupByLibrary.simpleMessage("Bio"),
    "business": MessageLookupByLibrary.simpleMessage("Business"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cannotLink": m16,
    "cannotLoginWith": m17,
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
    "certificateIssueError": m18,
    "certificatePdfLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t get the certificate file, please try again",
    ),
    "certificatePdfPreparing": MessageLookupByLibrary.simpleMessage(
      "The certificate PDF is being prepared, please try again in a few minutes",
    ),
    "certificatesEarned": m19,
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
    "codeWebRecommendation": MessageLookupByLibrary.simpleMessage(
      "For a more comfortable coding experience on a larger screen, use the web version.",
    ),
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
    "continueWithRole": m20,
    "copyLink": MessageLookupByLibrary.simpleMessage("Copy Link"),
    "copyPortfolioLink": MessageLookupByLibrary.simpleMessage(
      "Copy portfolio link",
    ),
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
    "coursesAndStudents": m21,
    "creatingPdf": MessageLookupByLibrary.simpleMessage("Creating PDF..."),
    "currentPasswordLabel": MessageLookupByLibrary.simpleMessage(
      "Current Password",
    ),
    "customizeNotifications": MessageLookupByLibrary.simpleMessage(
      "Customize your notifications",
    ),
    "customizePortfolio": MessageLookupByLibrary.simpleMessage(
      "Customize portfolio",
    ),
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
    "dateOfBirthLabel": MessageLookupByLibrary.simpleMessage("Date of Birth"),
    "daysLearned": m22,
    "deleteAccount": MessageLookupByLibrary.simpleMessage("Delete Account"),
    "design": MessageLookupByLibrary.simpleMessage("Design"),
    "details": MessageLookupByLibrary.simpleMessage("Details"),
    "deviceIntegrityWarningAcknowledge": MessageLookupByLibrary.simpleMessage(
      "I understand",
    ),
    "deviceIntegrityWarningMessage": MessageLookupByLibrary.simpleMessage(
      "This device appears to be rooted or jailbroken, or is running tools that can modify apps. Other apps could read your account and learning data, or tamper with ForteX. You can keep using the app, but we recommend using a device with the manufacturer\'s original software.",
    ),
    "deviceIntegrityWarningTitle": MessageLookupByLibrary.simpleMessage(
      "Device security warning",
    ),
    "devices": MessageLookupByLibrary.simpleMessage("Logged In Devices"),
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
    "earned": MessageLookupByLibrary.simpleMessage("Earned"),
    "editCover": MessageLookupByLibrary.simpleMessage("Edit Cover"),
    "editIntroduction": MessageLookupByLibrary.simpleMessage(
      "Edit introduction",
    ),
    "editPortfolio": MessageLookupByLibrary.simpleMessage("Edit"),
    "editProfile": MessageLookupByLibrary.simpleMessage("Edit Profile"),
    "education": MessageLookupByLibrary.simpleMessage("Education"),
    "emailHint": MessageLookupByLibrary.simpleMessage("Enter your email"),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Email"),
    "emptyList": MessageLookupByLibrary.simpleMessage("Empty list"),
    "enrollNow": MessageLookupByLibrary.simpleMessage("Enroll Now"),
    "enrollmentDeveloping": MessageLookupByLibrary.simpleMessage(
      "Enrollment feature is under development",
    ),
    "error": MessageLookupByLibrary.simpleMessage("Error"),
    "errorGeneric": m23,
    "errorInvalidEmail": MessageLookupByLibrary.simpleMessage(
      "Invalid email address",
    ),
    "errorInvalidOtp": MessageLookupByLibrary.simpleMessage("Invalid OTP code"),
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
    "exerciseCompletion": m24,
    "exerciseDoExercise": MessageLookupByLibrary.simpleMessage("Do exercise"),
    "exerciseDoOnWeb": MessageLookupByLibrary.simpleMessage("Do on web"),
    "exerciseMinutes": m25,
    "exercisePoints": m26,
    "exerciseSubmit": MessageLookupByLibrary.simpleMessage("Submit"),
    "exerciseUnlimited": MessageLookupByLibrary.simpleMessage("Unlimited"),
    "exerciseViewScore": MessageLookupByLibrary.simpleMessage("View score"),
    "experience": MessageLookupByLibrary.simpleMessage("Experience"),
    "faqAndSupport": MessageLookupByLibrary.simpleMessage("FAQ and support"),
    "featureDeveloping": MessageLookupByLibrary.simpleMessage(
      "Feature is under development",
    ),
    "featuredCourses": MessageLookupByLibrary.simpleMessage("Featured Courses"),
    "featuredProjects": MessageLookupByLibrary.simpleMessage(
      "Featured Projects",
    ),
    "filter": MessageLookupByLibrary.simpleMessage("Filter"),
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
    "habit": MessageLookupByLibrary.simpleMessage("Habit"),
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
    "homeActionDoNow": MessageLookupByLibrary.simpleMessage("Start"),
    "homeActionJoin": MessageLookupByLibrary.simpleMessage("Join class"),
    "homeActionView": MessageLookupByLibrary.simpleMessage("View"),
    "homeAllClear": MessageLookupByLibrary.simpleMessage("Nothing to handle"),
    "homeChildLiveUntil": m27,
    "homeDoFirst": MessageLookupByLibrary.simpleMessage("DO FIRST"),
    "homeDoFirstDueToday": MessageLookupByLibrary.simpleMessage(
      "DO FIRST · DUE TODAY",
    ),
    "homeDoFirstOverdue": MessageLookupByLibrary.simpleMessage(
      "DO FIRST · OVERDUE",
    ),
    "homeRestTaskOfChild": m28,
    "homeRestTasks": m29,
    "homeTimelineLiveUntil": m30,
    "inProgress": MessageLookupByLibrary.simpleMessage("In Progress"),
    "instructor": MessageLookupByLibrary.simpleMessage("Instructor"),
    "interests": MessageLookupByLibrary.simpleMessage("Interests"),
    "introduction": MessageLookupByLibrary.simpleMessage("Introduction"),
    "jobDescription": MessageLookupByLibrary.simpleMessage("Job description"),
    "jobTitle": MessageLookupByLibrary.simpleMessage("Job title"),
    "jobTitleHint": MessageLookupByLibrary.simpleMessage("E.g: UI/UX Designer"),
    "joinedDate": MessageLookupByLibrary.simpleMessage("Joined Date"),
    "joinedOn": m31,
    "language": MessageLookupByLibrary.simpleMessage("Language"),
    "languageTitle": MessageLookupByLibrary.simpleMessage("Language"),
    "last7Days": MessageLookupByLibrary.simpleMessage("Last 7 days"),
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
    "lessonCodeHistoryPassRule": m32,
    "lessonCodeHistoryReopen": MessageLookupByLibrary.simpleMessage(
      "Reopen this code in the editor",
    ),
    "lessonCodeHistoryResult": MessageLookupByLibrary.simpleMessage("Result"),
    "lessonCodeHistoryResultValue": m33,
    "lessonCodeHistoryRunTime": MessageLookupByLibrary.simpleMessage(
      "Run time",
    ),
    "lessonCodeHistorySubmittedAt": MessageLookupByLibrary.simpleMessage(
      "Submitted",
    ),
    "lessonCompleted": MessageLookupByLibrary.simpleMessage("Completed"),
    "lessonCount": m34,
    "lessonInProgress": MessageLookupByLibrary.simpleMessage("In Progress"),
    "lessonLocked": MessageLookupByLibrary.simpleMessage("Locked"),
    "lessonNotStarted": MessageLookupByLibrary.simpleMessage("Not Started"),
    "lessonProgress": MessageLookupByLibrary.simpleMessage("Lesson Progress"),
    "lessonResumeFrom": m35,
    "lessonUnlockError": MessageLookupByLibrary.simpleMessage(
      "You need to complete the previous lesson to unlock this one",
    ),
    "lessonWatched": MessageLookupByLibrary.simpleMessage("Watched"),
    "lessonWatchedPercent": m36,
    "lessons": MessageLookupByLibrary.simpleMessage("lessons"),
    "lessonsCompleted": m37,
    "level": MessageLookupByLibrary.simpleMessage("Level"),
    "linkCopied": MessageLookupByLibrary.simpleMessage("Link copied"),
    "linkCopiedToShare": MessageLookupByLibrary.simpleMessage(
      "Link copied for sharing",
    ),
    "linkOnlyPortfolio": MessageLookupByLibrary.simpleMessage(
      "People with link",
    ),
    "linkOnlyProduction": m38,
    "linkWith": m39,
    "linkedAccounts": MessageLookupByLibrary.simpleMessage("Linked Accounts"),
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
    "liveAiFileUnreadable": m40,
    "liveAiFileUnreadableTitle": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t read text in the file",
    ),
    "liveAiFollowing": m41,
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
    "liveAiMaterialsGiven": m42,
    "liveAiMaterialsLabel": MessageLookupByLibrary.simpleMessage("Materials"),
    "liveAiMaterialsNone": MessageLookupByLibrary.simpleMessage("None yet"),
    "liveAiMaterialsOnly": MessageLookupByLibrary.simpleMessage(
      "Teacher materials are available",
    ),
    "liveAiMaterialsReplaceHint": MessageLookupByLibrary.simpleMessage(
      "New materials replace the old ones.",
    ),
    "liveAiMaterialsSet": MessageLookupByLibrary.simpleMessage("Added"),
    "liveAiMaterialsValue": m43,
    "liveAiPaste": MessageLookupByLibrary.simpleMessage("Paste content"),
    "liveAiPasteCounter": m44,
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
    "liveAiTranscriptValue": m45,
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
    "manageLayout": MessageLookupByLibrary.simpleMessage("Manage layout"),
    "managePlanBilling": MessageLookupByLibrary.simpleMessage(
      "Manage your plan and billing",
    ),
    "managePrivacySettings": MessageLookupByLibrary.simpleMessage(
      "Manage your privacy settings",
    ),
    "messageInstructor": MessageLookupByLibrary.simpleMessage(
      "Message instructor",
    ),
    "minuteCount": m46,
    "minutes": MessageLookupByLibrary.simpleMessage("min"),
    "more": MessageLookupByLibrary.simpleMessage("More"),
    "myPortfolio": MessageLookupByLibrary.simpleMessage("My Portfolio"),
    "newBadge": MessageLookupByLibrary.simpleMessage("NEW"),
    "newPasswordHint": MessageLookupByLibrary.simpleMessage(
      "Enter new password",
    ),
    "newPasswordLabel": MessageLookupByLibrary.simpleMessage("New Password"),
    "noDevices": MessageLookupByLibrary.simpleMessage("No devices found"),
    "noRoleError": MessageLookupByLibrary.simpleMessage(
      "You don\'t have a role, please register",
    ),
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
    "organizationProfile": MessageLookupByLibrary.simpleMessage(
      "Organization profile",
    ),
    "otpSubtitle": m47,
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
    "parentAccountLinkedChildren": m48,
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
    "parentAiActionNoteMax": m49,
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
    "parentAiAskingAbout": m50,
    "parentAiChangeChild": MessageLookupByLibrary.simpleMessage("Change child"),
    "parentAiEmptyBody": MessageLookupByLibrary.simpleMessage(
      "The assistant only sees what your child allows you to view: schedule, scores, attendance, homework, tuition.",
    ),
    "parentAiEmptyTitle": m51,
    "parentAiEntrySubtitle": MessageLookupByLibrary.simpleMessage(
      "Weekly summary, missing homework, feedback, tuition",
    ),
    "parentAiEntryTitle": m52,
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
    "parentAiThinking": m53,
    "parentAiTitle": MessageLookupByLibrary.simpleMessage("Assistant"),
    "parentAlertHomework": MessageLookupByLibrary.simpleMessage("Homework"),
    "parentAlertPartialDetail": m54,
    "parentAlertPartialFirst": m55,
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
    "parentAttendanceCellLabel": m56,
    "parentAttendanceNotExcused": MessageLookupByLibrary.simpleMessage(
      "No request sent",
    ),
    "parentAttendanceRateUnit": MessageLookupByLibrary.simpleMessage(
      "attendance",
    ),
    "parentAttendanceRequestLate": MessageLookupByLibrary.simpleMessage(
      "Send a late request",
    ),
    "parentAttendanceSentRequests": m57,
    "parentAttendanceSentRequestsPlain": MessageLookupByLibrary.simpleMessage(
      "Sent requests",
    ),
    "parentAttendanceSessionsUnit": MessageLookupByLibrary.simpleMessage(
      "sessions",
    ),
    "parentAttendanceStatSessions": MessageLookupByLibrary.simpleMessage(
      "Sessions",
    ),
    "parentAttendanceSummarySub": m58,
    "parentBuyAddCourse": MessageLookupByLibrary.simpleMessage("Add course"),
    "parentBuyAlreadyAdded": MessageLookupByLibrary.simpleMessage(
      "Already added",
    ),
    "parentBuyCancelOrder": MessageLookupByLibrary.simpleMessage(
      "Cancel order",
    ),
    "parentBuyCancelOrderContent": m59,
    "parentBuyCancelOrderTitle": MessageLookupByLibrary.simpleMessage(
      "Cancel this order?",
    ),
    "parentBuyChange": MessageLookupByLibrary.simpleMessage("Change"),
    "parentBuyChangeClass": MessageLookupByLibrary.simpleMessage(
      "Change class",
    ),
    "parentBuyClassFrom": m60,
    "parentBuyClassFull": MessageLookupByLibrary.simpleMessage("Full"),
    "parentBuyClassMissing": MessageLookupByLibrary.simpleMessage(
      "Class not chosen",
    ),
    "parentBuyClassSeats": m61,
    "parentBuyClose": MessageLookupByLibrary.simpleMessage("Close"),
    "parentBuyCouponApplied": m62,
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
    "parentBuyFor": m63,
    "parentBuyForChildCta": MessageLookupByLibrary.simpleMessage(
      "Buy for child",
    ),
    "parentBuyMissingClass": m64,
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
    "parentBuyOrderedByParent": m65,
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
    "parentBuySelectedCourses": m66,
    "parentBuySelfPaced": MessageLookupByLibrary.simpleMessage("Self-paced"),
    "parentBuyTitle": MessageLookupByLibrary.simpleMessage(
      "Buy courses for child",
    ),
    "parentBuyTotalCourses": m67,
    "parentChildAll": m68,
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
    "parentClassNoClassesMessage": m69,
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
    "parentClassQuizScore": m70,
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
    "parentCourseChildLearning": m71,
    "parentCourseDefaultName": MessageLookupByLibrary.simpleMessage("Course"),
    "parentCourseLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load course information. Please try again.",
    ),
    "parentCoursePendingOrder": m72,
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
    "parentEvalLateEarlyValue": m73,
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
    "parentEvalNoteSavedAt": m74,
    "parentEvalNoteSaving": MessageLookupByLibrary.simpleMessage("Saving…"),
    "parentEvalNoteTooLong": m75,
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
    "parentEvalTotal": m76,
    "parentEvalUnread": MessageLookupByLibrary.simpleMessage("Not viewed"),
    "parentEvalUntitled": MessageLookupByLibrary.simpleMessage("Session"),
    "parentHome": MessageLookupByLibrary.simpleMessage("Home"),
    "parentHomeAbsentClass": m77,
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
    "parentHomeChildrenStudyToday": m78,
    "parentHomeChildrenSyncFailed": MessageLookupByLibrary.simpleMessage(
      "The children list may not be up to date.",
    ),
    "parentHomeGradedClassesLabel": MessageLookupByLibrary.simpleMessage(
      "graded classes",
    ),
    "parentHomeGreetingFamily": m79,
    "parentHomeGreetingName": m80,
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
    "parentHomeTodoAllTitle": m81,
    "parentHomeTodoTitle": MessageLookupByLibrary.simpleMessage("To do"),
    "parentHomeTuitionAmount": m82,
    "parentHomeViewAllCount": m83,
    "parentHomeViewInsights": MessageLookupByLibrary.simpleMessage("Insights"),
    "parentHomeViewSchedule": MessageLookupByLibrary.simpleMessage(
      "View schedule",
    ),
    "parentHomeWeekNoSession": MessageLookupByLibrary.simpleMessage(
      "No session",
    ),
    "parentHomeWeekSessions": m84,
    "parentHomeWeekTitle": MessageLookupByLibrary.simpleMessage("This week"),
    "parentHomeWeekUpcoming": MessageLookupByLibrary.simpleMessage("Upcoming"),
    "parentHomeworkAllClearBody": m85,
    "parentHomeworkDaysLeft": m86,
    "parentHomeworkDetailLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load assignment information",
    ),
    "parentHomeworkDetailNotFound": MessageLookupByLibrary.simpleMessage(
      "Assignment information not found",
    ),
    "parentHomeworkDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Assignment details",
    ),
    "parentHomeworkDueAt": m87,
    "parentHomeworkEmptyAllMessage": m88,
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
    "parentHomeworkExpiredAt": m89,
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
    "parentHomeworkHoursLeft": m90,
    "parentHomeworkLastSubmitted": m91,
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
    "parentHomeworkOverdueDays": m92,
    "parentHomeworkOverdueUnderOneDay": MessageLookupByLibrary.simpleMessage(
      "Overdue by less than 1 day",
    ),
    "parentHomeworkPartialNotice": m93,
    "parentHomeworkShowingFirst": m94,
    "parentHomeworkShowingOf": m95,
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
    "parentHomeworkSubmissionCount": m96,
    "parentHomeworkTagCompleted": MessageLookupByLibrary.simpleMessage(
      "COMPLETED",
    ),
    "parentHomeworkTagDueOn": m97,
    "parentHomeworkTagExpired": MessageLookupByLibrary.simpleMessage("EXPIRED"),
    "parentHomeworkTagNoDue": MessageLookupByLibrary.simpleMessage(
      "NO DEADLINE",
    ),
    "parentHomeworkTagOverdue": MessageLookupByLibrary.simpleMessage("OVERDUE"),
    "parentHomeworkTagUrgent": MessageLookupByLibrary.simpleMessage("DUE SOON"),
    "parentHomeworkTestCasesPassed": m98,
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
    "parentInsightsPrevious": m99,
    "parentInsightsRuleBased": MessageLookupByLibrary.simpleMessage(
      "Figures are computed by fixed rules from grades, submissions and attendance (no AI).",
    ),
    "parentInsightsSeries": MessageLookupByLibrary.simpleMessage(
      "During the period",
    ),
    "parentInsightsStreakDays": m100,
    "parentInsightsSubmitted": MessageLookupByLibrary.simpleMessage(
      "Submitted",
    ),
    "parentInsightsSubmittedCount": m101,
    "parentInsightsSummary": MessageLookupByLibrary.simpleMessage("Summary"),
    "parentInsightsTabReport": MessageLookupByLibrary.simpleMessage("Report"),
    "parentInsightsTabScores": MessageLookupByLibrary.simpleMessage("Scores"),
    "parentInsightsTabTime": MessageLookupByLibrary.simpleMessage("Time"),
    "parentInsightsTabWeekly": MessageLookupByLibrary.simpleMessage("Weekly"),
    "parentLabelUnavailable": m102,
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
    "parentLearnHomeworkAwaitingReview": m103,
    "parentLearnHomeworkAwaitingReviewHint":
        MessageLookupByLibrary.simpleMessage(
          "Submitted, awaiting grade or not passed",
        ),
    "parentLearnHomeworkNotSubmitted": m104,
    "parentLearnHomeworkOverdue": m105,
    "parentLearnHomeworkToSubmit": m106,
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
    "parentLearningClassCount": m107,
    "parentLearningLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load learning data. Please try again.",
    ),
    "parentLearningNewInsights": m108,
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
    "parentLearningOverdueSoon": m109,
    "parentLearningTitle": MessageLookupByLibrary.simpleMessage(
      "Your child\'s learning",
    ),
    "parentLinkCancelFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t cancel the request, please try again.",
    ),
    "parentLinkCancelRequest": MessageLookupByLibrary.simpleMessage(
      "Cancel request",
    ),
    "parentLinkCancelRequestContent": m110,
    "parentLinkCancelRequestTitle": MessageLookupByLibrary.simpleMessage(
      "Cancel link request?",
    ),
    "parentLinkCancelledOn": m111,
    "parentLinkChild": MessageLookupByLibrary.simpleMessage(
      "Link child profile",
    ),
    "parentLinkChildUnlinked": MessageLookupByLibrary.simpleMessage(
      "Unlinked from your child.",
    ),
    "parentLinkCooldownUntil": m112,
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
    "parentLinkMessageTooLong": m113,
    "parentLinkPendingSentOn": m114,
    "parentLinkRejectedOn": m115,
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
    "parentLiveSummarySubtitle": m116,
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
    "parentManageChildrenError": m117,
    "parentMaterialNoLink": m118,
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
    "parentP1ScheduleRoom": m119,
    "parentP1TimetableDenied": MessageLookupByLibrary.simpleMessage(
      "You don\'t have permission to view this child\'s schedule",
    ),
    "parentP1TimetableEmpty": MessageLookupByLibrary.simpleMessage(
      "No timetable data yet",
    ),
    "parentP1TimetableFrom": m120,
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
    "parentP1TimetableRoom": m121,
    "parentP1TimetableTitle": MessageLookupByLibrary.simpleMessage(
      "Weekly timetable",
    ),
    "parentP1TimetableUntil": m122,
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
    "parentP2AbsenceReason": m123,
    "parentP2AbsenceRejected": MessageLookupByLibrary.simpleMessage("Rejected"),
    "parentP2AbsenceReviewNote": m124,
    "parentP2AbsenceSentAt": m125,
    "parentP2AbsenceUnknownStatus": MessageLookupByLibrary.simpleMessage(
      "Unknown",
    ),
    "parentP2AttendanceAbsent": MessageLookupByLibrary.simpleMessage("Absent"),
    "parentP2AttendanceCheckIn": m126,
    "parentP2AttendanceEmpty": MessageLookupByLibrary.simpleMessage(
      "No attendance data yet.",
    ),
    "parentP2AttendanceExcused": MessageLookupByLibrary.simpleMessage(
      "Excused",
    ),
    "parentP2AttendanceLate": MessageLookupByLibrary.simpleMessage("Late"),
    "parentP2AttendanceLateMinutes": m127,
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
    "parentP2FormReasonTooLong": m128,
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
    "parentP2SessionNumber": m129,
    "parentP2SessionPast": MessageLookupByLibrary.simpleMessage("Already held"),
    "parentP2StaleData": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t refresh, data may be out of date.",
    ),
    "parentP2UnknownClass": MessageLookupByLibrary.simpleMessage("Class"),
    "parentP3AiReportGenerating": MessageLookupByLibrary.simpleMessage(
      "Preparing the report…",
    ),
    "parentP3AiReportRefresh": MessageLookupByLibrary.simpleMessage("Refresh"),
    "parentP3AiReportSourceOther": m130,
    "parentP3AiReportSourceRule": MessageLookupByLibrary.simpleMessage(
      "Generated automatically by fixed rules from your child\'s scores, attendance and study time. Not written by a teacher.",
    ),
    "parentP3AiReportUnavailable": MessageLookupByLibrary.simpleMessage(
      "No report for this period yet. It is created once your child has enough learning data.",
    ),
    "parentP3AiReportUpdatedAt": m131,
    "parentP3AverageFocus": MessageLookupByLibrary.simpleMessage(
      "Avg. focus score",
    ),
    "parentP3FocusNote": MessageLookupByLibrary.simpleMessage(
      "The 0–100 score is computed automatically by fixed rules from video-watching behaviour (watch time, tab switches, inactivity).",
    ),
    "parentP3FocusOutOf100": m132,
    "parentP3FocusScoreTitle": MessageLookupByLibrary.simpleMessage(
      "Focus score (0–100)",
    ),
    "parentP3HoursMinutesValue": m133,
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
    "parentP3MinutesValue": m134,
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
    "parentP4OrderNumber": m135,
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
    "parentP5InvitationExpiresInDays": m136,
    "parentP5InvitationExpiresInHours": m137,
    "parentP5InvitationInvitesYou": m138,
    "parentP5InvitationReject": MessageLookupByLibrary.simpleMessage("Decline"),
    "parentP5InvitationRejectContent": m139,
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
    "parentP5TeacherContext": m140,
    "parentP5TeacherFallbackName": MessageLookupByLibrary.simpleMessage(
      "Teacher",
    ),
    "parentPayAmountBillions": m141,
    "parentPayAmountButton": m142,
    "parentPayAmountMillions": m143,
    "parentPayAmountThousands": m144,
    "parentPayBackToTuition": MessageLookupByLibrary.simpleMessage(
      "Back to Tuition",
    ),
    "parentPayCourses": MessageLookupByLibrary.simpleMessage("Courses"),
    "parentPayCreatedBy": m145,
    "parentPayDemoLabel": MessageLookupByLibrary.simpleMessage("Sample data"),
    "parentPayDeniedChild": m146,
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
    "parentPayHoldUntil": m147,
    "parentPayLateNote": MessageLookupByLibrary.simpleMessage(
      "Payment received after the deadline, it will be refunded.",
    ),
    "parentPayMonth": m148,
    "parentPayMonthShort": m149,
    "parentPayOnBehalf": MessageLookupByLibrary.simpleMessage("Pay for child"),
    "parentPayOrderedByChild": m150,
    "parentPayQrAccount": MessageLookupByLibrary.simpleMessage("Account no."),
    "parentPayQrAmount": MessageLookupByLibrary.simpleMessage("Amount"),
    "parentPayQrChecking": MessageLookupByLibrary.simpleMessage("Checking…"),
    "parentPayQrConfirm": MessageLookupByLibrary.simpleMessage(
      "I\'ve transferred",
    ),
    "parentPayQrContent": MessageLookupByLibrary.simpleMessage("Description"),
    "parentPayQrCopied": m151,
    "parentPayQrCopy": m152,
    "parentPayQrCreateFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t create the payment code",
    ),
    "parentPayQrExhausted": MessageLookupByLibrary.simpleMessage(
      "No transfer yet. We keep reconciling in the background.",
    ),
    "parentPayQrExpiresIn": m153,
    "parentPayQrNoQr": MessageLookupByLibrary.simpleMessage(
      "Transfer using the details below.",
    ),
    "parentPayQrNotFound": m154,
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
    "parentPermLinkedSince": m155,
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
    "parentPermSummary": m156,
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
    "parentProgressLoadedScope": m157,
    "parentProgressNoChildMessage": MessageLookupByLibrary.simpleMessage(
      "Link your child\'s account to follow their learning progress.",
    ),
    "parentProgressNoChildTitle": MessageLookupByLibrary.simpleMessage(
      "No linked child yet",
    ),
    "parentProgressNoCourses": MessageLookupByLibrary.simpleMessage(
      "No courses yet",
    ),
    "parentProgressNoCoursesBody": m158,
    "parentProgressNoData": MessageLookupByLibrary.simpleMessage(
      "No progress data yet",
    ),
    "parentProgressNoDataMessage": MessageLookupByLibrary.simpleMessage(
      "The system has no progress data for your child yet.",
    ),
    "parentProgressShowingCourses": m159,
    "parentProgressStudyingCompleted": m160,
    "parentProgressTimeout": MessageLookupByLibrary.simpleMessage(
      "Connection timed out. Please try again.",
    ),
    "parentProgressTitle": MessageLookupByLibrary.simpleMessage(
      "Learning progress",
    ),
    "parentRecommendedEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "The system has no per-child course recommendations yet.",
    ),
    "parentRecommendedEmptyTitle": m161,
    "parentRecommendedFree": MessageLookupByLibrary.simpleMessage("Free"),
    "parentRecommendedLessons": m162,
    "parentRecommendedRuleSubtitle": MessageLookupByLibrary.simpleMessage(
      "Based on the courses your child is taking",
    ),
    "parentRecommendedSkillSubtitle": MessageLookupByLibrary.simpleMessage(
      "Based on learning skill analysis",
    ),
    "parentRecordingChip": MessageLookupByLibrary.simpleMessage("Recording"),
    "parentRecordingDurationHm": m163,
    "parentRecordingDurationM": m164,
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
    "parentRecordingForbiddenTextNamed": m165,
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
    "parentRecordingPart": m166,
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
    "parentReminderMessage": m167,
    "parentScheduleDayHeader": m168,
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
    "parentScheduleQuickAttendance": m169,
    "parentScheduleStatUnexcused": MessageLookupByLibrary.simpleMessage(
      "Unexcused absences",
    ),
    "parentScheduleStatWeekSessions": MessageLookupByLibrary.simpleMessage(
      "Sessions left this week",
    ),
    "parentScheduleTitle": MessageLookupByLibrary.simpleMessage(
      "Your child\'s schedule",
    ),
    "parentScheduleTopicFallback": m170,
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
    "parentSessionMessageNamed": m171,
    "parentSessionMessageTeacher": MessageLookupByLibrary.simpleMessage(
      "Message teacher",
    ),
    "parentSessionRequestLeave": MessageLookupByLibrary.simpleMessage(
      "Request leave for this class",
    ),
    "parentSessionShareMenu": MessageLookupByLibrary.simpleMessage(
      "Share session",
    ),
    "parentSessionShareSummary": m172,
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
    "parentUnlinkChildContent": m173,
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
    "personalEventDeleteTitle": m174,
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
    "personalEventRemindBefore": m175,
    "personalEventReminderDays": m176,
    "personalEventReminderHours": m177,
    "personalEventReminderMinutes": m178,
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
    "publicPortfolio": MessageLookupByLibrary.simpleMessage("Public"),
    "pushForegroundFallbackTitle": MessageLookupByLibrary.simpleMessage(
      "New notification",
    ),
    "pushForegroundView": MessageLookupByLibrary.simpleMessage("View"),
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
    "resendOtpIn": m179,
    "resetPasswordButton": MessageLookupByLibrary.simpleMessage(
      "Reset Password",
    ),
    "resetPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Reset Password",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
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
    "scheduleOpenItem": m180,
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
    "sendResetCode": MessageLookupByLibrary.simpleMessage("Send Recovery Code"),
    "serverNotConfigured": MessageLookupByLibrary.simpleMessage(
      "Server not configured",
    ),
    "sessionDetailAttendance": MessageLookupByLibrary.simpleMessage(
      "Attendance",
    ),
    "sessionDetailAttendedRange": m181,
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
    "sessionDetailCheckedInAt": m182,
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
    "settingsNotifChildFocusAlerts": MessageLookupByLibrary.simpleMessage(
      "Alert when my child loses focus",
    ),
    "settingsNotifChildFocusAlertsHint": MessageLookupByLibrary.simpleMessage(
      "When your child switches apps or leaves the screen a lot during a video lesson",
    ),
    "settingsNotifCourseUpdates": MessageLookupByLibrary.simpleMessage(
      "Course updates and new lessons",
    ),
    "settingsNotifLoadFailed": m183,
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
    "settingsTheme": MessageLookupByLibrary.simpleMessage("Color mode"),
    "settingsThemeDark": MessageLookupByLibrary.simpleMessage("Dark"),
    "settingsThemeLight": MessageLookupByLibrary.simpleMessage("Light"),
    "settingsThemeSystem": MessageLookupByLibrary.simpleMessage("Match device"),
    "settingsThemeVariant": MessageLookupByLibrary.simpleMessage(
      "Seasonal theme",
    ),
    "settingsThemeVariantHint": MessageLookupByLibrary.simpleMessage(
      "Changes the app\'s colors and decorations. Applies right away and works in light and dark mode.",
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
    "skillName": MessageLookupByLibrary.simpleMessage("Skill name"),
    "skillNameHint": MessageLookupByLibrary.simpleMessage(
      "E.g: UI Design, Figma, React...",
    ),
    "skills": MessageLookupByLibrary.simpleMessage("Skills"),
    "skillsEarned": MessageLookupByLibrary.simpleMessage("Skills Earned"),
    "splashTagline": MessageLookupByLibrary.simpleMessage(
      "Elevating education",
    ),
    "status": MessageLookupByLibrary.simpleMessage("Status"),
    "streak": MessageLookupByLibrary.simpleMessage("Streak"),
    "student": MessageLookupByLibrary.simpleMessage("Student"),
    "studentAbsenceAccountHint": MessageLookupByLibrary.simpleMessage(
      "Requests sent by you or your parents",
    ),
    "studentAbsenceCancelConfirmBody": m184,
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
    "studentAbsenceReasonTooLong": m185,
    "studentAbsenceRequestAction": MessageLookupByLibrary.simpleMessage(
      "Request absence",
    ),
    "studentAbsenceRequesterLabel": MessageLookupByLibrary.simpleMessage(
      "Sent by",
    ),
    "studentAbsenceRequesterParent": m186,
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
    "studentAchievementBadgeCount": m187,
    "studentAchievementBadgesLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load badges. Please try again.",
    ),
    "studentAchievementBadgesUnlocked": m188,
    "studentAchievementCompeteWalletTitle":
        MessageLookupByLibrary.simpleMessage("Compete & Wallet"),
    "studentAchievementContinueCourseFallback":
        MessageLookupByLibrary.simpleMessage("Your course"),
    "studentAchievementContinueLesson": m189,
    "studentAchievementContinueTag": MessageLookupByLibrary.simpleMessage(
      "Continue learning",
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
    "studentAchievementLevelBadge": m190,
    "studentAchievementLevelLabel": m191,
    "studentAchievementLevelProgress": MessageLookupByLibrary.simpleMessage(
      "Level progress",
    ),
    "studentAchievementLevelProgressComplete":
        MessageLookupByLibrary.simpleMessage("Current level goal completed!"),
    "studentAchievementLevelProgressHint": m192,
    "studentAchievementLevelProgressTo": m193,
    "studentAchievementPodHoursLabel": MessageLookupByLibrary.simpleMessage(
      "Study time",
    ),
    "studentAchievementPodHoursValue": m194,
    "studentAchievementPodLessonsLabel": MessageLookupByLibrary.simpleMessage(
      "Completed",
    ),
    "studentAchievementPodLessonsValue": m195,
    "studentAchievementPodStreakLabel": MessageLookupByLibrary.simpleMessage(
      "Streak",
    ),
    "studentAchievementPodStreakValue": m196,
    "studentAchievementShortcutCoins": MessageLookupByLibrary.simpleMessage(
      "Coins",
    ),
    "studentAchievementShortcutVouchers": MessageLookupByLibrary.simpleMessage(
      "Vouchers",
    ),
    "studentAchievementStreakTitle": m197,
    "studentAchievementTotalStudyMinutes": m198,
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
    "studentAchievementXpEarned": m199,
    "studentAchievementXpValue": m200,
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
    "studentAiActionSentTo": m201,
    "studentAiActionSentToast": MessageLookupByLibrary.simpleMessage(
      "Message sent",
    ),
    "studentAiAskingAbout": m202,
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
    "studentAiRateLimited": m203,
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
    "studentAllCoursesCount": m204,
    "studentAllCoursesEmptySubtitle": MessageLookupByLibrary.simpleMessage(
      "You haven\'t enrolled in any courses. Explore the course library to start your learning journey!",
    ),
    "studentAllCoursesEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No courses yet",
    ),
    "studentAllCoursesFilterAll": m205,
    "studentAllCoursesFilterCompleted": m206,
    "studentAllCoursesFilterInProgress": m207,
    "studentAllCoursesNoMatchSubtitle": MessageLookupByLibrary.simpleMessage(
      "Try changing the keyword or status filter.",
    ),
    "studentAllCoursesOverviewLabel": MessageLookupByLibrary.simpleMessage(
      "Overall learning progress",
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
    "studentAssignmentDaysLeft": m208,
    "studentAssignmentDescription": MessageLookupByLibrary.simpleMessage(
      "Description",
    ),
    "studentAssignmentDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Assignment details",
    ),
    "studentAssignmentDueAt": m209,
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
    "studentAssignmentScore": m210,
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
      "Submit this assignment on the ForteX website. The app does not support submitting yet.",
    ),
    "studentAssignmentSubmittedAt": m211,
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
    "studentAssignmentsTabLabel": m212,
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
    "studentAttendanceClassCount": m213,
    "studentAttendanceEmpty": MessageLookupByLibrary.simpleMessage(
      "No attendance records yet.",
    ),
    "studentAttendanceExcused": MessageLookupByLibrary.simpleMessage("Excused"),
    "studentAttendanceLate": MessageLookupByLibrary.simpleMessage("Late"),
    "studentAttendanceLateMinutes": m214,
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
    "studentCartClearBody": m215,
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
    "studentCartNeedClass": m216,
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
    "studentCartTitleCount": m217,
    "studentCartTooltip": MessageLookupByLibrary.simpleMessage("Cart"),
    "studentCartTooltipCount": m218,
    "studentCartTotalCount": m219,
    "studentCartView": MessageLookupByLibrary.simpleMessage("View cart"),
    "studentCertVerifyCourse": MessageLookupByLibrary.simpleMessage("Course"),
    "studentCertVerifyInvalid": MessageLookupByLibrary.simpleMessage(
      "Invalid certificate or certificate not found.",
    ),
    "studentCertVerifyIssued": m220,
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
      "Completion certificate",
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
      "Academic credentials",
    ),
    "studentCertificateHeroTitle": MessageLookupByLibrary.simpleMessage(
      "Certificates & Diplomas",
    ),
    "studentCertificateHeroVerifyNote": MessageLookupByLibrary.simpleMessage(
      "Each certificate has a verifiable certificate number",
    ),
    "studentCertificateInstructor": m221,
    "studentCertificateInvalidBadge": MessageLookupByLibrary.simpleMessage(
      "No longer valid",
    ),
    "studentCertificateIssuedCount": m222,
    "studentCertificateNotEligible": MessageLookupByLibrary.simpleMessage(
      "Complete the course before requesting a certificate.",
    ),
    "studentCertificateSectionIssued": MessageLookupByLibrary.simpleMessage(
      "Issued certificates",
    ),
    "studentCertificateValidBadge": MessageLookupByLibrary.simpleMessage(
      "Valid",
    ),
    "studentCheckoutBank": MessageLookupByLibrary.simpleMessage(
      "Manual bank transfer",
    ),
    "studentCheckoutBankSub": MessageLookupByLibrary.simpleMessage(
      "Enter the account number and message",
    ),
    "studentCheckoutClass": m223,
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
    "studentCheckoutVoucherApplied": m224,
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
    "studentCheckoutVoucherMin": m225,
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
    "studentClassPickerFrom": m226,
    "studentClassPickerFull": MessageLookupByLibrary.simpleMessage("Full"),
    "studentClassPickerJoined": MessageLookupByLibrary.simpleMessage("Joined"),
    "studentClassPickerLoadError": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load classes",
    ),
    "studentClassPickerOpen": MessageLookupByLibrary.simpleMessage("Open"),
    "studentClassPickerSeats": m227,
    "studentClassPickerSubtitle": m228,
    "studentClassPickerTitle": MessageLookupByLibrary.simpleMessage(
      "Choose a class",
    ),
    "studentCodeActual": MessageLookupByLibrary.simpleMessage("Actual"),
    "studentCodeAssignmentNotSubmitted": MessageLookupByLibrary.simpleMessage(
      "Not submitted yet",
    ),
    "studentCodeAssignmentSubmittedAt": m229,
    "studentCodeAutoSaved": m230,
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
    "studentCodeDueAt": m231,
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
    "studentCodeErrRateLimitedWait": m232,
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
    "studentCodeHistoryItemTitle": m233,
    "studentCodeHistoryLate": m234,
    "studentCodeHistoryTests": m235,
    "studentCodeHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "Submission history",
    ),
    "studentCodeInput": MessageLookupByLibrary.simpleMessage("Input"),
    "studentCodeInsertKey": m236,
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
    "studentCodeLanguageUnavailable": m237,
    "studentCodeLastResult": MessageLookupByLibrary.simpleMessage(
      "View last submission",
    ),
    "studentCodeLatePenalty": m238,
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
    "studentCodeLimits": m239,
    "studentCodeLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load the problem",
    ),
    "studentCodeMemory": MessageLookupByLibrary.simpleMessage("Memory"),
    "studentCodeMs": m240,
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
    "studentCodePoints": m241,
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
    "studentCodeResultSubtitle": m242,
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
    "studentCodeRoomFinishMessage": m243,
    "studentCodeRoomFinishMessageAll": m244,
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
    "studentCodeRoomProblemMeta": m245,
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
    "studentCodeSampleLabel": m246,
    "studentCodeSampleSummary": m247,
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
    "studentCodeTestTitle": m248,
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
    "studentCoinBonus": m249,
    "studentCoinBuyHistory": MessageLookupByLibrary.simpleMessage(
      "Coin purchases",
    ),
    "studentCoinBuyTitle": MessageLookupByLibrary.simpleMessage("Buy coins"),
    "studentCoinDiscount": m250,
    "studentCoinFeatured": MessageLookupByLibrary.simpleMessage("Popular"),
    "studentCoinGiftAmount": MessageLookupByLibrary.simpleMessage("Coins"),
    "studentCoinGiftChange": MessageLookupByLibrary.simpleMessage("Change"),
    "studentCoinGiftConfirm": MessageLookupByLibrary.simpleMessage("Gift"),
    "studentCoinGiftConfirmText": MessageLookupByLibrary.simpleMessage(
      "Gifts can\'t be undone.",
    ),
    "studentCoinGiftConfirmTitle": m251,
    "studentCoinGiftDoneText": m252,
    "studentCoinGiftDoneTitle": m253,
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
    "studentCoinGiftInsufficient": m254,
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
    "studentCoinGiftRemaining": m255,
    "studentCoinGiftSelf": MessageLookupByLibrary.simpleMessage(
      "You can\'t gift coins to yourself",
    ),
    "studentCoinGiftSubmit": m256,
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
    "studentCoinHistoryTotal": m257,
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
    "studentCoinsBalance": m258,
    "studentCoinsCancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "studentCoinsConfirm": m259,
    "studentCoinsCost": m260,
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
    "studentContestAgendaToday": m261,
    "studentContestAlreadySubmittedBody": MessageLookupByLibrary.simpleMessage(
      "Each participant can submit only once.",
    ),
    "studentContestAnswerPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Your answer…",
    ),
    "studentContestAnswered": m262,
    "studentContestAnswersAt": m263,
    "studentContestAnswersPending": MessageLookupByLibrary.simpleMessage(
      "Answers are published after the contest ends.",
    ),
    "studentContestAutoSubmittedTitle": MessageLookupByLibrary.simpleMessage(
      "Time is up, your answers were submitted",
    ),
    "studentContestAwardCertificate": m264,
    "studentContestAwardPending": MessageLookupByLibrary.simpleMessage(
      "Rank and prizes are available after results are finalized.",
    ),
    "studentContestAwardTitle": MessageLookupByLibrary.simpleMessage(
      "Your award",
    ),
    "studentContestAwardVoucherCode": m265,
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
    "studentContestCertificateIssued": m266,
    "studentContestCertificateLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load the certificate",
    ),
    "studentContestCertificateMin": m267,
    "studentContestCertificateNone": MessageLookupByLibrary.simpleMessage(
      "You have no certificate for this contest.",
    ),
    "studentContestCertificateNumber": m268,
    "studentContestCertificateRank": m269,
    "studentContestCertificateTitle": MessageLookupByLibrary.simpleMessage(
      "Contest certificate",
    ),
    "studentContestCodingOnWeb": MessageLookupByLibrary.simpleMessage(
      "Coding contests are done on the ForteX website.",
    ),
    "studentContestContinue": MessageLookupByLibrary.simpleMessage("Continue"),
    "studentContestCourse": m270,
    "studentContestDescription": MessageLookupByLibrary.simpleMessage(
      "Description",
    ),
    "studentContestDetailTitle": MessageLookupByLibrary.simpleMessage(
      "Contest",
    ),
    "studentContestDuration": m271,
    "studentContestEmpty": MessageLookupByLibrary.simpleMessage(
      "No contests yet",
    ),
    "studentContestEmptyFiltered": MessageLookupByLibrary.simpleMessage(
      "No contests in this tab",
    ),
    "studentContestEmptyMine": MessageLookupByLibrary.simpleMessage(
      "You have not joined any contest yet",
    ),
    "studentContestEndsAt": m272,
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
    "studentContestJoinFailed": m273,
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
    "studentContestLeaderboardOpenProfile": m274,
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
    "studentContestNowMarker": MessageLookupByLibrary.simpleMessage("Now"),
    "studentContestParticipants": m275,
    "studentContestParticipantsMax": m276,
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
    "studentContestPoints": m277,
    "studentContestPreparing": MessageLookupByLibrary.simpleMessage(
      "Preparing questions…",
    ),
    "studentContestPrizeCertificate": MessageLookupByLibrary.simpleMessage(
      "Certificate",
    ),
    "studentContestPrizeRank": m278,
    "studentContestPrizeRankRange": m279,
    "studentContestPrizeVoucher": m280,
    "studentContestPrizes": MessageLookupByLibrary.simpleMessage("Prizes"),
    "studentContestQuestionCount": m281,
    "studentContestQuestionLabel": m282,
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
    "studentContestRegisteredUpcoming": m283,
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
    "studentContestReviewAccepted": m284,
    "studentContestReviewCorrect": MessageLookupByLibrary.simpleMessage(
      "Correct",
    ),
    "studentContestReviewCorrectOption": MessageLookupByLibrary.simpleMessage(
      "Correct answer",
    ),
    "studentContestReviewExplanation": m285,
    "studentContestReviewNoAnswer": MessageLookupByLibrary.simpleMessage(
      "No answer",
    ),
    "studentContestReviewTitle": MessageLookupByLibrary.simpleMessage(
      "Answers and explanations",
    ),
    "studentContestReviewWrong": MessageLookupByLibrary.simpleMessage(
      "Incorrect",
    ),
    "studentContestReviewYourAnswer": m286,
    "studentContestReviewYourOption": MessageLookupByLibrary.simpleMessage(
      "Your choice",
    ),
    "studentContestSchedule": MessageLookupByLibrary.simpleMessage("Schedule"),
    "studentContestServerScore": m287,
    "studentContestStart": MessageLookupByLibrary.simpleMessage("Start"),
    "studentContestStartFailed": MessageLookupByLibrary.simpleMessage(
      "Could not start the contest",
    ),
    "studentContestStartsAt": m288,
    "studentContestSubmit": MessageLookupByLibrary.simpleMessage("Submit"),
    "studentContestSubmitConfirmBody": m289,
    "studentContestSubmitConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Submit your answers?",
    ),
    "studentContestSubmitFailed": m290,
    "studentContestSubmittedAt": m291,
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
    "studentContestUntil": m292,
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
    "studentCourseCategoryInstructor": m293,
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
      "Excellently completed",
    ),
    "studentCourseContentSummary": m294,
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
    "studentCourseHeroStudents": m295,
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
    "studentDiscussionCommentsTitle": m296,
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
    "studentDiscussionReplyCount": m297,
    "studentDiscussionSubmit": MessageLookupByLibrary.simpleMessage("Post"),
    "studentDiscussionSubmitFailed": MessageLookupByLibrary.simpleMessage(
      "Could not post. Please try again.",
    ),
    "studentDiscussionTitleLabel": MessageLookupByLibrary.simpleMessage(
      "Title",
    ),
    "studentDiscussionTitleTooLong": m298,
    "studentDiscussionTitleTooShort": m299,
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
    "studentEvalLateEarlyValue": m300,
    "studentEvalMetrics": MessageLookupByLibrary.simpleMessage("Metrics"),
    "studentEvalMinutes": m301,
    "studentEvalMinutesOf": m302,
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
    "studentExerciseIndexLabel": m303,
    "studentExerciseListTitle": m304,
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
    "studentExercisePassedCount": m305,
    "studentExercisePointsShort": m306,
    "studentExerciseProgress": MessageLookupByLibrary.simpleMessage(
      "Exercise progress",
    ),
    "studentExerciseTimeLimitShort": m307,
    "studentExploreFeaturedBadge": MessageLookupByLibrary.simpleMessage(
      "Featured course",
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
    "studentExplorePriceFree": MessageLookupByLibrary.simpleMessage("Free"),
    "studentExplorePricePaid": MessageLookupByLibrary.simpleMessage("Paid"),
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
    "studentExtensionApprovedDetail": m308,
    "studentExtensionApprovedTitle": MessageLookupByLibrary.simpleMessage(
      "Extension approved",
    ),
    "studentExtensionCurrentDue": m309,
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
    "studentExtensionPendingDetail": m310,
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
    "studentExtensionRejectedNote": m311,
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
    "studentFamilyRequestDob": m312,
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
    "studentFamilyUnlinkConfirmMessage": m313,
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
    "studentFriendBlockMessage": m314,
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
    "studentFriendDurationDays": m315,
    "studentFriendDurationHours": m316,
    "studentFriendDurationMinutes": m317,
    "studentFriendDurationSeconds": m318,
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
    "studentFriendErrorCooldownAfter": m319,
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
    "studentFriendRequestsBadge": m320,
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
    "studentFriendSearchMinChars": m321,
    "studentFriendThisPerson": MessageLookupByLibrary.simpleMessage(
      "this person",
    ),
    "studentFriendUnblock": MessageLookupByLibrary.simpleMessage("Unblock"),
    "studentFriendUnfriend": MessageLookupByLibrary.simpleMessage("Unfriend"),
    "studentFriendUnfriendMessage": m322,
    "studentFriendUnfriendTitle": MessageLookupByLibrary.simpleMessage(
      "Unfriend?",
    ),
    "studentFriendsTabBlocked": MessageLookupByLibrary.simpleMessage("Blocked"),
    "studentFriendsTabFriends": MessageLookupByLibrary.simpleMessage("Friends"),
    "studentFriendsTabFriendsCount": m323,
    "studentFriendsTabRequests": MessageLookupByLibrary.simpleMessage(
      "Requests",
    ),
    "studentFriendsTabRequestsCount": m324,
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
    "studentGoalsCompletedCount": m325,
    "studentGoalsCustomCategoryHint": MessageLookupByLibrary.simpleMessage(
      "Enter a custom category (e.g. Reading, Project...)",
    ),
    "studentGoalsDayTitle": m326,
    "studentGoalsDoneBadge": m327,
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
      "You\'ve completed 100% of today\'s goals.",
    ),
    "studentGoalsQuoteEmpty": MessageLookupByLibrary.simpleMessage(
      "Set clear study goals for today.",
    ),
    "studentGoalsQuoteHalf": MessageLookupByLibrary.simpleMessage(
      "Keep going, you\'re almost done for the day!",
    ),
    "studentGoalsQuoteNone": MessageLookupByLibrary.simpleMessage(
      "Start your day with a first goal.",
    ),
    "studentGoalsQuoteStarted": MessageLookupByLibrary.simpleMessage(
      "Good start. Keep the pace.",
    ),
    "studentGoalsSuggestLesson": MessageLookupByLibrary.simpleMessage(
      "Learn 1 new lesson",
    ),
    "studentGoalsSuggestQuiz": MessageLookupByLibrary.simpleMessage(
      "Take a quiz",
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
    "studentGradesGradedBy": m328,
    "studentGradesLatest": MessageLookupByLibrary.simpleMessage("Latest"),
    "studentGradesNoData": MessageLookupByLibrary.simpleMessage(
      "No data available",
    ),
    "studentGradesScore": m329,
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
    "studentGroupApproveMessage": m330,
    "studentGroupApproveTitle": MessageLookupByLibrary.simpleMessage(
      "Approve request?",
    ),
    "studentGroupApprovedToast": MessageLookupByLibrary.simpleMessage(
      "Request approved",
    ),
    "studentGroupBan": MessageLookupByLibrary.simpleMessage("Ban from group"),
    "studentGroupBanMessage": m331,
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
    "studentGroupCancelRequestMessage": m332,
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
    "studentGroupDeleteTypeName": m333,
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
    "studentGroupInviteLimit": m334,
    "studentGroupInviteRejectedLine": m335,
    "studentGroupInviteResultTitle": MessageLookupByLibrary.simpleMessage(
      "Invite result",
    ),
    "studentGroupInviteSearchHint": MessageLookupByLibrary.simpleMessage(
      "Search your friends",
    ),
    "studentGroupInviteSend": m336,
    "studentGroupInvitedCount": m337,
    "studentGroupJoin": MessageLookupByLibrary.simpleMessage("Join"),
    "studentGroupJoinedToast": MessageLookupByLibrary.simpleMessage(
      "You joined the group",
    ),
    "studentGroupLeave": MessageLookupByLibrary.simpleMessage("Leave group"),
    "studentGroupLeaveMessage": m338,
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
    "studentGroupMaxMembersBelowCount": m339,
    "studentGroupMaxMembersError": m340,
    "studentGroupMemberActions": MessageLookupByLibrary.simpleMessage(
      "Member actions",
    ),
    "studentGroupMemberCount": m341,
    "studentGroupMemberCountMax": m342,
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
    "studentGroupNameError": m343,
    "studentGroupNoDescription": MessageLookupByLibrary.simpleMessage(
      "This group has no description yet.",
    ),
    "studentGroupNotFound": MessageLookupByLibrary.simpleMessage(
      "This group does not exist or you cannot view it.",
    ),
    "studentGroupOwnerNote": MessageLookupByLibrary.simpleMessage(
      "You are the owner. The owner cannot leave the group.",
    ),
    "studentGroupPrivacyLabel": m344,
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
    "studentGroupRejectMessage": m345,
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
    "studentGroupRemoveMessage": m346,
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
    "studentGroupUnbanMessage": m347,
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
    "studentGroupYourRole": m348,
    "studentGroupsTitle": MessageLookupByLibrary.simpleMessage("Study groups"),
    "studentHeaderNotificationsUnread": m349,
    "studentHelpEmailAddress": MessageLookupByLibrary.simpleMessage(
      "support@fortex.edu.vn",
    ),
    "studentHelpEmailOpenFailed": m350,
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
    "studentHomeGoalsRemaining": m351,
    "studentHomeGoalsSetSubtitle": MessageLookupByLibrary.simpleMessage(
      "Set 1–2 study goals for today",
    ),
    "studentHomeGoalsSetTitle": MessageLookupByLibrary.simpleMessage(
      "Set today\'s goals",
    ),
    "studentHomeGreetingFallbackName": MessageLookupByLibrary.simpleMessage(
      "there",
    ),
    "studentHomeGreetingTitle": m352,
    "studentHomeNextLessonGoalDesc": m353,
    "studentHomeNextLessonGoalTitle": MessageLookupByLibrary.simpleMessage(
      "Complete the next lesson",
    ),
    "studentHomeNextSessionEyebrow": m354,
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
      "View details",
    ),
    "studentHomeStudyToday": m355,
    "studentHomeTodayAssignments": m356,
    "studentHomeTodaySessions": m357,
    "studentHomeWeeklyAchievementsTitle": MessageLookupByLibrary.simpleMessage(
      "This week\'s achievements",
    ),
    "studentInstructorAbout": MessageLookupByLibrary.simpleMessage("About"),
    "studentInstructorCourseCount": m358,
    "studentInstructorCoursesOf": m359,
    "studentInstructorCoursesTitle": MessageLookupByLibrary.simpleMessage(
      "Instructor\'s courses",
    ),
    "studentInstructorDepartment": MessageLookupByLibrary.simpleMessage(
      "Department",
    ),
    "studentInstructorDurationHoursMinutes": m360,
    "studentInstructorDurationMinutes": m361,
    "studentInstructorEducation": MessageLookupByLibrary.simpleMessage(
      "Education",
    ),
    "studentInstructorExperience": MessageLookupByLibrary.simpleMessage(
      "Experience",
    ),
    "studentInstructorExperienceYears": m362,
    "studentInstructorFallbackName": MessageLookupByLibrary.simpleMessage(
      "Instructor",
    ),
    "studentInstructorFree": MessageLookupByLibrary.simpleMessage("Free"),
    "studentInstructorJoinedSince": m363,
    "studentInstructorLessons": m364,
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
    "studentInstructorPrice": m365,
    "studentInstructorProfileHidden": MessageLookupByLibrary.simpleMessage(
      "This instructor has hidden their personal information. You can still view their courses.",
    ),
    "studentInstructorProfileTitle": MessageLookupByLibrary.simpleMessage(
      "Instructor profile",
    ),
    "studentInstructorReviewCount": m366,
    "studentInstructorReviewCourse": m367,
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
    "studentInstructorStudentCount": m368,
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
    "studentLeaderboardPoints": m369,
    "studentLeaderboardPointsCount": m370,
    "studentLeaderboardRank": m371,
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
      "Modules & courses",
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
    "studentLearningStreakAtRiskBody": m372,
    "studentLearningStreakAtRiskTitle": MessageLookupByLibrary.simpleMessage(
      "You haven\'t studied today",
    ),
    "studentLearningStreakDayActive": m373,
    "studentLearningStreakDayInactive": m374,
    "studentLearningStreakDaysInRow": MessageLookupByLibrary.simpleMessage(
      "days in a row",
    ),
    "studentLearningStreakFreezeScope": m375,
    "studentLearningStreakGentle": m376,
    "studentLearningStreakHomeAtRiskSubtitle":
        MessageLookupByLibrary.simpleMessage(
          "Study one lesson before midnight to keep it",
        ),
    "studentLearningStreakHomeAtRiskTitle": m377,
    "studentLearningStreakLongest": m378,
    "studentLearningStreakSemantics": m379,
    "studentLearningStreakStrongBody": m380,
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
    "studentLearningStreakWhatCountsBody": m381,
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
    "studentLessonContentPartCount": m382,
    "studentLessonContentProgressLabel": m383,
    "studentLessonContentSectionLessonBadge": m384,
    "studentLessonContentStatusCompleted": MessageLookupByLibrary.simpleMessage(
      "Completed",
    ),
    "studentLessonContentStatusInProgress":
        MessageLookupByLibrary.simpleMessage("In progress"),
    "studentLessonContentTotalDuration": m385,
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
    "studentLessonCount": m386,
    "studentLessonCountShort": m387,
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
    "studentLessonIndexedTitle": m388,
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
    "studentLessonQuizIncompleteMessage": m389,
    "studentLessonQuizIncompleteTitle": MessageLookupByLibrary.simpleMessage(
      "Exercises not finished",
    ),
    "studentLessonSkip": MessageLookupByLibrary.simpleMessage("Skip"),
    "studentLessonSubContents": m390,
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
    "studentLessonsProgressShort": m391,
    "studentLevelTitle": m392,
    "studentLiveAssignmentsMore": MessageLookupByLibrary.simpleMessage(
      "Load more",
    ),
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
    "studentLiveChatTooLong": m393,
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
    "studentLiveParticipantCount": m394,
    "studentLiveParticipantYou": m395,
    "studentLiveParticipantsRolesUnavailable":
        MessageLookupByLibrary.simpleMessage(
          "Couldn\'t load roles. Showing names only.",
        ),
    "studentLiveParticipantsTitle": m396,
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
    "studentLiveRecordingItem": m397,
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
    "studentLiveScreenShareLabel": m398,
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
    "studentMinutes": m399,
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
    "studentMsgAttachRemove": m400,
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
    "studentMsgMembers": m401,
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
    "studentMsgTypingOne": m402,
    "studentMsgTypingSomeone": MessageLookupByLibrary.simpleMessage(
      "Someone is typing…",
    ),
    "studentMsgUnknownUser": MessageLookupByLibrary.simpleMessage("User"),
    "studentMsgUnmute": MessageLookupByLibrary.simpleMessage(
      "Unmute notifications",
    ),
    "studentMsgUnpin": MessageLookupByLibrary.simpleMessage("Unpin"),
    "studentMsgUnreadBadge": m403,
    "studentMsgYesterday": MessageLookupByLibrary.simpleMessage("Yesterday"),
    "studentMsgYou": m404,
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
    "studentNotesAtTimestamp": m405,
    "studentNotesCharCount": m406,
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
    "studentNotesDaysAgo": m407,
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
    "studentNotesHeader": m408,
    "studentNotesHoursAgo": m409,
    "studentNotesJustNow": MessageLookupByLibrary.simpleMessage("Just now"),
    "studentNotesLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load your notes.",
    ),
    "studentNotesMinutesAgo": m410,
    "studentNotesSaveButton": MessageLookupByLibrary.simpleMessage("Save note"),
    "studentNotesSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t save the note. Your text has been kept.",
    ),
    "studentNotesSaving": MessageLookupByLibrary.simpleMessage("Saving..."),
    "studentNotesSyncedBadge": MessageLookupByLibrary.simpleMessage(
      "Synced with web",
    ),
    "studentNotesTooLong": m411,
    "studentNotesUpdated": MessageLookupByLibrary.simpleMessage("Note updated"),
    "studentNotesVideoDemoBadge": MessageLookupByLibrary.simpleMessage(
      "SAMPLE VIDEO (DEMO)",
    ),
    "studentNotifDaysAgo": m412,
    "studentNotifEarlier": MessageLookupByLibrary.simpleMessage("Earlier"),
    "studentNotifEmptySubtitle": MessageLookupByLibrary.simpleMessage(
      "You\'ll be notified when there are new updates on courses, assignments or events.",
    ),
    "studentNotifEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No notifications",
    ),
    "studentNotifHoursAgo": m413,
    "studentNotifLoadError": MessageLookupByLibrary.simpleMessage(
      "Unable to load notifications",
    ),
    "studentNotifMarkAllRead": MessageLookupByLibrary.simpleMessage(
      "Mark all read",
    ),
    "studentNotifMinutesAgo": m414,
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
    "studentOrdersItemsMore": m415,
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
    "studentPayCancelTitle": m416,
    "studentPayCoinLabel": m417,
    "studentPayKeepOrder": MessageLookupByLibrary.simpleMessage("Keep order"),
    "studentPayManualNote": MessageLookupByLibrary.simpleMessage(
      "Use the exact transfer note so the system can match it.",
    ),
    "studentPayMore": MessageLookupByLibrary.simpleMessage("More options"),
    "studentPayNotForSale": MessageLookupByLibrary.simpleMessage(
      "This course is no longer for sale.",
    ),
    "studentPayOrderCourses": m418,
    "studentPayOrderLabel": m419,
    "studentPayParentOrder": MessageLookupByLibrary.simpleMessage(
      "Your parent created this order, so only they can cancel it.",
    ),
    "studentPayRecheckIn": m420,
    "studentPayResultCancelledText": MessageLookupByLibrary.simpleMessage(
      "You can order the course again any time.",
    ),
    "studentPayResultCancelledTitle": MessageLookupByLibrary.simpleMessage(
      "Order cancelled",
    ),
    "studentPayResultCoinsText": m421,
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
      "Student account",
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
    "studentPortfolioAssistantLimitedUntil": m422,
    "studentPortfolioAssistantOpen": MessageLookupByLibrary.simpleMessage(
      "AI assistant",
    ),
    "studentPortfolioAssistantPromptIntro":
        MessageLookupByLibrary.simpleMessage("Write my intro"),
    "studentPortfolioAssistantPromptProjects":
        MessageLookupByLibrary.simpleMessage("Describe my projects"),
    "studentPortfolioAssistantPromptSkills":
        MessageLookupByLibrary.simpleMessage("Suggest skills"),
    "studentPortfolioAssistantQuota": m423,
    "studentPortfolioAssistantResetAt": m424,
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
    "studentPortfolioFieldTooLong": m425,
    "studentPortfolioFixErrors": MessageLookupByLibrary.simpleMessage(
      "Fill in headline, about and full name",
    ),
    "studentPortfolioHideSection": m426,
    "studentPortfolioItemDelete": MessageLookupByLibrary.simpleMessage(
      "Delete",
    ),
    "studentPortfolioItemEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "studentPortfolioKeepEditing": MessageLookupByLibrary.simpleMessage(
      "Keep editing",
    ),
    "studentPortfolioLimitReached": m427,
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
    "studentPortfolioRemoveItem": m428,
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
    "studentPortfolioShowSection": m429,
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
    "studentPortfolioUpdatedAt": m430,
    "studentPublicProfileAchievements": MessageLookupByLibrary.simpleMessage(
      "Featured achievements",
    ),
    "studentPublicProfileActivity": MessageLookupByLibrary.simpleMessage(
      "Learning activity",
    ),
    "studentPublicProfileActivityCount": m431,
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
    "studentPublicProfileJoined": m432,
    "studentPublicProfileLevel": MessageLookupByLibrary.simpleMessage("Level"),
    "studentPublicProfileLevelNext": m433,
    "studentPublicProfileLevelValue": m434,
    "studentPublicProfileNotFound": MessageLookupByLibrary.simpleMessage(
      "Profile not found.",
    ),
    "studentPublicProfilePoints": MessageLookupByLibrary.simpleMessage(
      "Points",
    ),
    "studentPublicProfilePrivate": MessageLookupByLibrary.simpleMessage(
      "This profile is private.",
    ),
    "studentPublicProfileStatCourses": m435,
    "studentPublicProfileStatLevel": m436,
    "studentPublicProfileStatPoints": m437,
    "studentPublicProfileStatStreak": m438,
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
    "studentPublicProfileWeeklyMinutesBar": m439,
    "studentPublicProfileWeeklyMinutesTotal": m440,
    "studentQuizAttemptLimitNote": MessageLookupByLibrary.simpleMessage(
      "Each quiz is limited to 5 attempts",
    ),
    "studentQuizAttemptsLeft": m441,
    "studentQuizAttemptsUnlimited": MessageLookupByLibrary.simpleMessage(
      "Unlimited attempts",
    ),
    "studentQuizBenchmarkAbove": m442,
    "studentQuizBenchmarkBelow": m443,
    "studentQuizBenchmarkLabel": m444,
    "studentQuizCannotLoad": MessageLookupByLibrary.simpleMessage(
      "Unable to load quiz",
    ),
    "studentQuizConfirmFlagged": m445,
    "studentQuizConfirmSubmitTitle": MessageLookupByLibrary.simpleMessage(
      "Submit quiz?",
    ),
    "studentQuizConfirmUnanswered": m446,
    "studentQuizConfirmUnansweredFlagged": m447,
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
      "Congratulations, you passed!",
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
    "studentQuizHeaderProgress": m448,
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
    "studentQuizHistoryMinutes": m449,
    "studentQuizHistoryPassed": MessageLookupByLibrary.simpleMessage("Passed"),
    "studentQuizHistoryRetry": MessageLookupByLibrary.simpleMessage(
      "Try again",
    ),
    "studentQuizHistorySeconds": m450,
    "studentQuizHistoryStandalone": MessageLookupByLibrary.simpleMessage(
      "Standalone quiz",
    ),
    "studentQuizHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "Quiz history",
    ),
    "studentQuizHistoryToday": m451,
    "studentQuizKeepWorking": MessageLookupByLibrary.simpleMessage(
      "Keep working",
    ),
    "studentQuizLegendAnswered": MessageLookupByLibrary.simpleMessage(
      "Answered",
    ),
    "studentQuizLegendCurrent": MessageLookupByLibrary.simpleMessage("Current"),
    "studentQuizLegendFlagged": m452,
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
      "Accuracy",
    ),
    "studentQuizMetricCorrectPercent": m453,
    "studentQuizMetricReward": MessageLookupByLibrary.simpleMessage("Reward"),
    "studentQuizMetricSpeed": MessageLookupByLibrary.simpleMessage("Speed"),
    "studentQuizMetricStreak": m454,
    "studentQuizMetricTime": MessageLookupByLibrary.simpleMessage("Time"),
    "studentQuizMetricTimeLimit": m455,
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
    "studentQuizNextLockedDesc": m456,
    "studentQuizNextUnlocked": MessageLookupByLibrary.simpleMessage(
      "Next lesson unlocked",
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
    "studentQuizPacePerQuestion": m457,
    "studentQuizPaceStandard": MessageLookupByLibrary.simpleMessage(
      "Standard pace",
    ),
    "studentQuizPaletteButton": MessageLookupByLibrary.simpleMessage("Grid"),
    "studentQuizPaletteTitle": m458,
    "studentQuizPassRate": m459,
    "studentQuizProgressLabel": m460,
    "studentQuizQuestionCount": m461,
    "studentQuizQuestionIndex": m462,
    "studentQuizQuestionOf": m463,
    "studentQuizQuestionPalette": MessageLookupByLibrary.simpleMessage(
      "Question palette",
    ),
    "studentQuizResultAnalysisLabel": MessageLookupByLibrary.simpleMessage(
      "Detailed attempt analysis",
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
      "You didn\'t get any question wrong.",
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
    "studentQuizScore": m464,
    "studentQuizScoreLabel": MessageLookupByLibrary.simpleMessage("Score"),
    "studentQuizScoreUnsynced": m465,
    "studentQuizSkip": MessageLookupByLibrary.simpleMessage("Skip"),
    "studentQuizStampMastery": MessageLookupByLibrary.simpleMessage(
      "Excellent",
    ),
    "studentQuizStampNeedsWork": MessageLookupByLibrary.simpleMessage(
      "Needs review",
    ),
    "studentQuizStampPassed": MessageLookupByLibrary.simpleMessage("Passed"),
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
    "studentQuizSubmitWithUnanswered": m466,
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
    "studentReportHandledOn": m467,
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
    "studentReportSentOn": m468,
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
    "studentReviewCount": m469,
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
    "studentReviewHelpful": m470,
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
    "studentReviewStarLabel": m471,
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
    "studentScheduleActivityCount": m472,
    "studentScheduleCategoryLabel": MessageLookupByLibrary.simpleMessage(
      "Timetable",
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
    "studentScheduleMonthEventDays": m473,
    "studentScheduleMonthYear": m474,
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
    "studentScheduleTeacherShort": m475,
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
    "studentSearchEmptyQuery": m476,
    "studentSearchHint": MessageLookupByLibrary.simpleMessage(
      "Search courses, lessons...",
    ),
    "studentSearchHistoryReason": MessageLookupByLibrary.simpleMessage(
      "Related to your searches",
    ),
    "studentSearchInCourse": m477,
    "studentSearchKeywordInvalid": MessageLookupByLibrary.simpleMessage(
      "Keywords must be 1 to 100 characters.",
    ),
    "studentSearchLearningReason": MessageLookupByLibrary.simpleMessage(
      "Related to your learning",
    ),
    "studentSearchLesson": MessageLookupByLibrary.simpleMessage("Lesson"),
    "studentSearchLessons": m478,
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
    "studentSearchQuizInLesson": m479,
    "studentSearchRatingReason": m480,
    "studentSearchRecent": MessageLookupByLibrary.simpleMessage(
      "Recent searches",
    ),
    "studentSearchRecommended": MessageLookupByLibrary.simpleMessage(
      "Recommended for you",
    ),
    "studentSearchResultCount": m481,
    "studentSearchSeeAllLessons": m482,
    "studentSearchSeeAllQuizzes": m483,
    "studentSearchTrendingTitle": MessageLookupByLibrary.simpleMessage(
      "Trending searches",
    ),
    "studentSectionSummary": m484,
    "studentSectionTitle": m485,
    "studentSessionExpired": MessageLookupByLibrary.simpleMessage(
      "Your session has expired. Please sign in again.",
    ),
    "studentSessionNumber": m486,
    "studentStreakBalance": MessageLookupByLibrary.simpleMessage("Balance"),
    "studentStreakBought": MessageLookupByLibrary.simpleMessage(
      "Bought 1 streak freeze",
    ),
    "studentStreakBuy": m487,
    "studentStreakDaysUnit": MessageLookupByLibrary.simpleMessage("days"),
    "studentStreakFreezeHint": MessageLookupByLibrary.simpleMessage(
      "A freeze keeps your streak when you skip one day.",
    ),
    "studentStreakFreezes": MessageLookupByLibrary.simpleMessage(
      "Streak freezes",
    ),
    "studentStreakLongest": m488,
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
    "studentVoucherDiscount": m489,
    "studentVoucherEmpty": MessageLookupByLibrary.simpleMessage(
      "No vouchers yet",
    ),
    "studentVoucherExpired": MessageLookupByLibrary.simpleMessage("Expired"),
    "studentVoucherExpiry": m490,
    "studentVoucherHubActionFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t update the voucher. Try again.",
    ),
    "studentVoucherHubAnyOrder": MessageLookupByLibrary.simpleMessage(
      "Any order",
    ),
    "studentVoucherHubEnds": m491,
    "studentVoucherHubFirstOrder": MessageLookupByLibrary.simpleMessage(
      "First order only",
    ),
    "studentVoucherHubLeft": m492,
    "studentVoucherHubLoadError": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load vouchers",
    ),
    "studentVoucherHubMax": m493,
    "studentVoucherHubMinOrder": m494,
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
    "studentVoucherHubSavedCount": m495,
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
    "studentVoucherPoints": m496,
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
    "studentW1ArticleImageAlt": m497,
    "studentW1ContinueCourseCompleted": MessageLookupByLibrary.simpleMessage(
      "Course completed",
    ),
    "studentW1ContinueLessonMeta": m498,
    "studentW1LessonBookmarkCourse": MessageLookupByLibrary.simpleMessage(
      "Save course",
    ),
    "studentW1LessonHeaderTitle": m499,
    "studentW1LessonUnbookmarkCourse": MessageLookupByLibrary.simpleMessage(
      "Remove course from saved",
    ),
    "studentW2AcademicJourneyLabel": MessageLookupByLibrary.simpleMessage(
      "Academic journey",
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
      "Hall of achievements",
    ),
    "studentW2AchievementHeaderTitle": MessageLookupByLibrary.simpleMessage(
      "Achievements & Rewards",
    ),
    "studentW2AchievementLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load achievements",
    ),
    "studentW2AppVersion": m500,
    "studentW2BadgeCategoryEmpty": MessageLookupByLibrary.simpleMessage(
      "No badges in this category yet",
    ),
    "studentW2BadgeEarned": MessageLookupByLibrary.simpleMessage("Earned"),
    "studentW2BadgeLocked": MessageLookupByLibrary.simpleMessage("Locked"),
    "studentW2BadgeNoDescription": MessageLookupByLibrary.simpleMessage(
      "No description yet",
    ),
    "studentW2BadgePillFeat": MessageLookupByLibrary.simpleMessage("Feats"),
    "studentW2BadgePillHabit": MessageLookupByLibrary.simpleMessage("Habits"),
    "studentW2BadgePillLearning": MessageLookupByLibrary.simpleMessage(
      "Learning",
    ),
    "studentW2BadgesUnlocked": m501,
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
      "Hall of fame",
    ),
    "studentW2HallOfFameTitle": MessageLookupByLibrary.simpleMessage(
      "Honor board",
    ),
    "studentW2InProgress": MessageLookupByLibrary.simpleMessage("In progress"),
    "studentW2LevelRoadmapTitle": MessageLookupByLibrary.simpleMessage(
      "Level path",
    ),
    "studentW2PercentComplete": m502,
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
    "swipeToChangeProfile": MessageLookupByLibrary.simpleMessage(
      "Swipe to change profile",
    ),
    "switchProfile": MessageLookupByLibrary.simpleMessage("Switch profile"),
    "switchRole": MessageLookupByLibrary.simpleMessage("Switch Role"),
    "systemProfile": MessageLookupByLibrary.simpleMessage("System profile"),
    "tabAchievements": MessageLookupByLibrary.simpleMessage("Achievements"),
    "tabChildren": MessageLookupByLibrary.simpleMessage("Children"),
    "tabNotifications": MessageLookupByLibrary.simpleMessage("Notifications"),
    "tabOverview": MessageLookupByLibrary.simpleMessage("Overview"),
    "takePhoto": MessageLookupByLibrary.simpleMessage("Take photo"),
    "tapToSelect": MessageLookupByLibrary.simpleMessage("Tap to select"),
    "teacherAbsenceAllClasses": MessageLookupByLibrary.simpleMessage(
      "All classes",
    ),
    "teacherAbsenceApprove": MessageLookupByLibrary.simpleMessage("Approve"),
    "teacherAbsenceApproveMessage": m503,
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
    "teacherApplicantCertificate": m504,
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
    "teacherApplicantRejectionReason": m505,
    "teacherApplicantResubmissionCount": m506,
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
    "teacherApplicantYears": m507,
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
    "teacherAssignmentDeadline": m508,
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
    "teacherAssignmentLanguages": m509,
    "teacherAssignmentLate": MessageLookupByLibrary.simpleMessage(
      "Late submission",
    ),
    "teacherAssignmentLateSummary": m510,
    "teacherAssignmentLateValue": m511,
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
    "teacherAssignmentViewSubmissions": m512,
    "teacherAssignmentsClosed": MessageLookupByLibrary.simpleMessage("Closed"),
    "teacherAssignmentsDue": m513,
    "teacherAssignmentsOpen": MessageLookupByLibrary.simpleMessage("Open"),
    "teacherAssignmentsPickClass": MessageLookupByLibrary.simpleMessage(
      "Choose a class",
    ),
    "teacherAssignmentsTitle": MessageLookupByLibrary.simpleMessage(
      "Assignments",
    ),
    "teacherAttAll": m514,
    "teacherAttAllPresent": MessageLookupByLibrary.simpleMessage(
      "Whole class present",
    ),
    "teacherAttAllPresentDone": m515,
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
    "teacherAttCountAbsent": m516,
    "teacherAttCountExcused": m517,
    "teacherAttCountLate": m518,
    "teacherAttCountPresent": m519,
    "teacherAttExceptions": m520,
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
    "teacherAttNotStarted": m521,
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
    "teacherAttRemaining": m522,
    "teacherAttRetry": MessageLookupByLibrary.simpleMessage("Retry sending"),
    "teacherAttRowHint": m523,
    "teacherAttSaveWhenOnline": MessageLookupByLibrary.simpleMessage(
      "Save when online",
    ),
    "teacherAttSearch": MessageLookupByLibrary.simpleMessage("Search students"),
    "teacherAttSetAll": MessageLookupByLibrary.simpleMessage("Set whole class"),
    "teacherAttSetAllMessage": m524,
    "teacherAttStay": MessageLookupByLibrary.simpleMessage("Keep editing"),
    "teacherAttUnmarked": MessageLookupByLibrary.simpleMessage("Not marked"),
    "teacherAttachActions": MessageLookupByLibrary.simpleMessage(
      "Material actions",
    ),
    "teacherAttachDeleteBody": m525,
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
    "teacherAttachTitleCount": m526,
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
    "teacherAttendanceNoteTitle": m527,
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
    "teacherAttendanceSaveUncertain": m528,
    "teacherAttendanceSaved": MessageLookupByLibrary.simpleMessage(
      "Attendance saved.",
    ),
    "teacherAttendanceSearch": MessageLookupByLibrary.simpleMessage(
      "Search students",
    ),
    "teacherAttendanceSelectStatusFirst": MessageLookupByLibrary.simpleMessage(
      "Select a status before adding a note.",
    ),
    "teacherAttendanceSummary": m529,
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
    "teacherClassAbsencePending": m530,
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
    "teacherClassAssignmentDue": m531,
    "teacherClassAttAbsent": m532,
    "teacherClassAttAbsentLower": m533,
    "teacherClassAttAttention": MessageLookupByLibrary.simpleMessage(
      "need attention",
    ),
    "teacherClassAttAttentionChip": m534,
    "teacherClassAttBySession": MessageLookupByLibrary.simpleMessage(
      "By session",
    ),
    "teacherClassAttByStudent": MessageLookupByLibrary.simpleMessage(
      "By student",
    ),
    "teacherClassAttEmpty": MessageLookupByLibrary.simpleMessage(
      "No sessions held yet",
    ),
    "teacherClassAttExcused": m535,
    "teacherClassAttExcusedLower": m536,
    "teacherClassAttFull": MessageLookupByLibrary.simpleMessage(
      "Full attendance",
    ),
    "teacherClassAttLate": m537,
    "teacherClassAttLateLower": m538,
    "teacherClassAttMissing": m539,
    "teacherClassAttNoAttention": MessageLookupByLibrary.simpleMessage(
      "Everyone is above 90%",
    ),
    "teacherClassAttNoData": MessageLookupByLibrary.simpleMessage(
      "Not marked yet",
    ),
    "teacherClassAttPresent": MessageLookupByLibrary.simpleMessage("present"),
    "teacherClassAttSessionSummary": m540,
    "teacherClassAttSessions": MessageLookupByLibrary.simpleMessage("sessions"),
    "teacherClassAttStudentSummary": m541,
    "teacherClassAttTitle": m542,
    "teacherClassAttTitleShort": MessageLookupByLibrary.simpleMessage(
      "Attendance",
    ),
    "teacherClassAttendanceRow": MessageLookupByLibrary.simpleMessage(
      "Term attendance",
    ),
    "teacherClassCardStudentCount": m543,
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
    "teacherClassEnrolledDate": m544,
    "teacherClassEnrollmentStatus": m545,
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
    "teacherClassGradebookSub": m546,
    "teacherClassJoinedOn": m547,
    "teacherClassManageStudents": MessageLookupByLibrary.simpleMessage(
      "Manage students",
    ),
    "teacherClassMonthShort": m548,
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
    "teacherClassOpensAt": m549,
    "teacherClassPast": MessageLookupByLibrary.simpleMessage("Held"),
    "teacherClassPendingRequests": m550,
    "teacherClassReadOnly": MessageLookupByLibrary.simpleMessage("View only"),
    "teacherClassRecurringSchedules": MessageLookupByLibrary.simpleMessage(
      "Recurring schedule",
    ),
    "teacherClassRemoveMessage": MessageLookupByLibrary.simpleMessage(
      "You can add them again later.",
    ),
    "teacherClassRemoveTitle": m551,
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
    "teacherClassSessionLabel": m552,
    "teacherClassSessionTitle": m553,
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
    "teacherClassStudentJoined": m554,
    "teacherClassStudentsCount": m555,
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
    "teacherClassYou": m556,
    "teacherClassesAccessible": MessageLookupByLibrary.simpleMessage(
      "With access",
    ),
    "teacherClassesAssigned": MessageLookupByLibrary.simpleMessage("Assigned"),
    "teacherClassesClearFilters": MessageLookupByLibrary.simpleMessage(
      "Clear filters",
    ),
    "teacherClassesEmptyAccessible": m557,
    "teacherClassesEmptyAssigned": m558,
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
    "teacherContactParentOf": m559,
    "teacherContactSearch": MessageLookupByLibrary.simpleMessage(
      "Student or parent name",
    ),
    "teacherContactTitle": MessageLookupByLibrary.simpleMessage(
      "Message a student",
    ),
    "teacherContentAddTitle": m560,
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
    "teacherContentEditTitle": m561,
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
    "teacherContestEnd": m562,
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
    "teacherContestQuestionsDuration": m563,
    "teacherContestQuizLabel": MessageLookupByLibrary.simpleMessage(
      "Your question set",
    ),
    "teacherContestQuizOption": m564,
    "teacherContestRejectReason": m565,
    "teacherContestSaveDraft": MessageLookupByLibrary.simpleMessage(
      "Save draft",
    ),
    "teacherContestScore": m566,
    "teacherContestStart": m567,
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
    "teacherContestsSubtitle": m568,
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
    "teacherCourseEmptyLessons": m569,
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
    "teacherCourseLessonCount": m570,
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
    "teacherCourseStudentCount": m571,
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
    "teacherCoursesPageSummary": m572,
    "teacherCoursesSearchLabel": MessageLookupByLibrary.simpleMessage(
      "Search my courses",
    ),
    "teacherCoursesTagline": MessageLookupByLibrary.simpleMessage(
      "Share your knowledge, your way.",
    ),
    "teacherCoursesTitle": MessageLookupByLibrary.simpleMessage(
      "Personal courses",
    ),
    "teacherCoursesTotalPersonal": m573,
    "teacherCoursesVideoUploads": MessageLookupByLibrary.simpleMessage(
      "Video uploads",
    ),
    "teacherCreateShort": MessageLookupByLibrary.simpleMessage("Create"),
    "teacherDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "teacherDeleteFailed": m574,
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
    "teacherDiscussionReplies": m575,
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
    "teacherDrawerRole": m576,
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
    "teacherEarningsMinShort": m577,
    "teacherEarningsMinWithdrawal": m578,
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
    "teacherEarningsSentOn": m579,
    "teacherEarningsTitle": MessageLookupByLibrary.simpleMessage(
      "Personal earnings",
    ),
    "teacherEarningsTotalIn": MessageLookupByLibrary.simpleMessage(
      "total earned",
    ),
    "teacherEarningsWithdraw": MessageLookupByLibrary.simpleMessage("Withdraw"),
    "teacherEarningsWithdrawRow": m580,
    "teacherEarningsWithdrawSubtitle": MessageLookupByLibrary.simpleMessage(
      "Request status and history",
    ),
    "teacherEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "teacherEditOnWeb": MessageLookupByLibrary.simpleMessage("Edit on web"),
    "teacherEditOnWebCodingContest": MessageLookupByLibrary.simpleMessage(
      "Coding contests need their problems and test cases edited on the ForteX website (Teacher → Contests). The app can only edit multiple-choice contests.",
    ),
    "teacherEnrollmentsEmpty": MessageLookupByLibrary.simpleMessage(
      "No students have enrolled in this course yet.",
    ),
    "teacherEnrollmentsPageSummary": m581,
    "teacherEnrollmentsSubtitle": m582,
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
    "teacherErrorLiveRoomFailed": MessageLookupByLibrary.simpleMessage(
      "Could not create the live room. Please try again.",
    ),
    "teacherErrorLiveStateConflict": MessageLookupByLibrary.simpleMessage(
      "The live session has already started or ended. Reload to see its latest status.",
    ),
    "teacherErrorLiveUnavailable": MessageLookupByLibrary.simpleMessage(
      "The live server is temporarily unreachable. Please try again in a few minutes.",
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
    "teacherErrorValidationField": m583,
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
    "teacherEvalParentsNotified": m584,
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
    "teacherEvalScore": m585,
    "teacherEvalSeeAll": m586,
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
    "teacherExerciseDeleteTestcaseTooltip": m587,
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
    "teacherExerciseLimits": m588,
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
    "teacherExerciseManageDeleteTitle": m589,
    "teacherExerciseManageEditTest": m590,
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
    "teacherExerciseManageSubmissionCount": m591,
    "teacherExerciseManageSubmissionTitle": m592,
    "teacherExerciseManageSubmissionsTab": MessageLookupByLibrary.simpleMessage(
      "Submissions",
    ),
    "teacherExerciseManageSubmittedAt": MessageLookupByLibrary.simpleMessage(
      "Submitted at",
    ),
    "teacherExerciseManageTests": m593,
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
    "teacherExerciseMemoryLimitRange": m594,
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
    "teacherExerciseTestcaseTitle": m595,
    "teacherExerciseTimeLimitRange": m596,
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
    "teacherFieldInvalid": m597,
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
    "teacherFinalFinalizedAt": m598,
    "teacherFinalNeedColumns": MessageLookupByLibrary.simpleMessage(
      "The gradebook has no columns yet. Add columns and enter scores before calculating.",
    ),
    "teacherFinalNotFinalized": MessageLookupByLibrary.simpleMessage(
      "Not finalized",
    ),
    "teacherFinalNoteTitle": MessageLookupByLibrary.simpleMessage(
      "Final comment",
    ),
    "teacherFinalOverrideAverage": m599,
    "teacherFinalOverrideAvgShort": m600,
    "teacherFinalOverrideGpa": MessageLookupByLibrary.simpleMessage("GPA"),
    "teacherFinalOverrideGpaInvalid": MessageLookupByLibrary.simpleMessage(
      "GPA must be between 0 and 4",
    ),
    "teacherFinalOverrideGpaRange": MessageLookupByLibrary.simpleMessage(
      "From 0 to 4",
    ),
    "teacherFinalOverrideGpaShort": m601,
    "teacherFinalOverrideHintAuto": MessageLookupByLibrary.simpleMessage(
      "From the calculated score",
    ),
    "teacherFinalOverrideHintManual": m602,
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
    "teacherFinalRank": m603,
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
    "teacherFormFieldRequired": m604,
    "teacherFormSaving": MessageLookupByLibrary.simpleMessage("Saving…"),
    "teacherFormUnsaved": MessageLookupByLibrary.simpleMessage(
      "You have unsaved changes",
    ),
    "teacherGenerateSkippedCancelled": MessageLookupByLibrary.simpleMessage(
      "Session cancelled",
    ),
    "teacherGenerateSkippedDuplicate": MessageLookupByLibrary.simpleMessage(
      "Session already exists",
    ),
    "teacherGenerateSkippedOverlap": MessageLookupByLibrary.simpleMessage(
      "Schedule overlap",
    ),
    "teacherGenerateSkippedRoomBusy": MessageLookupByLibrary.simpleMessage(
      "Room already booked",
    ),
    "teacherGenerateSkippedUnknown": MessageLookupByLibrary.simpleMessage(
      "Could not generate session",
    ),
    "teacherGenerateSummary": m605,
    "teacherGotIt": MessageLookupByLibrary.simpleMessage("Got it"),
    "teacherGradeAddColumn": MessageLookupByLibrary.simpleMessage("Add column"),
    "teacherGradeAvg": MessageLookupByLibrary.simpleMessage("Avg"),
    "teacherGradeByColumn": MessageLookupByLibrary.simpleMessage("By column"),
    "teacherGradeByStudent": MessageLookupByLibrary.simpleMessage("By student"),
    "teacherGradeClassAvg": MessageLookupByLibrary.simpleMessage("class avg"),
    "teacherGradeColumnActions": m606,
    "teacherGradeColumnAdd": MessageLookupByLibrary.simpleMessage(
      "Add grade column",
    ),
    "teacherGradeColumnConfigEdit": MessageLookupByLibrary.simpleMessage(
      "Edit column configuration",
    ),
    "teacherGradeColumnDelete": MessageLookupByLibrary.simpleMessage(
      "Delete column configuration",
    ),
    "teacherGradeColumnDeleteConfirm": m607,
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
    "teacherGradeColumnOption": m608,
    "teacherGradeColumnSub": m609,
    "teacherGradeColumnSubtitle": m610,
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
    "teacherGradeFinalizeIncomplete": m611,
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
    "teacherGradeInputLabel": m612,
    "teacherGradeItemSubtitle": m613,
    "teacherGradeLeaveTitle": MessageLookupByLibrary.simpleMessage(
      "Grades not saved",
    ),
    "teacherGradeLeftClass": MessageLookupByLibrary.simpleMessage("Left class"),
    "teacherGradeLockedAt": m614,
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
    "teacherGradeMax": m615,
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
    "teacherGradeSaveErrors": m616,
    "teacherGradeSaveNew": m617,
    "teacherGradeSaved": MessageLookupByLibrary.simpleMessage("Grades saved"),
    "teacherGradeSavedCount": m618,
    "teacherGradeScaleInvalid": MessageLookupByLibrary.simpleMessage(
      "Max score must be greater than 0; weight within (0, 1].",
    ),
    "teacherGradeStudentCol": MessageLookupByLibrary.simpleMessage("Student"),
    "teacherGradeStudentError": m619,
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
    "teacherGradeTypeInvalid": m620,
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
    "teacherGradeWeightShort": m621,
    "teacherGradebookEmpty": MessageLookupByLibrary.simpleMessage(
      "No students in the gradebook yet.",
    ),
    "teacherGradebookShort": MessageLookupByLibrary.simpleMessage("Gradebook"),
    "teacherGradebookTitle": MessageLookupByLibrary.simpleMessage(
      "Class gradebook",
    ),
    "teacherHomeAbsenceCount": m622,
    "teacherHomeAttendanceFor": m623,
    "teacherHomeAuthorCourses": MessageLookupByLibrary.simpleMessage(
      "Build courses",
    ),
    "teacherHomeAuthorCoursesSubtitle": MessageLookupByLibrary.simpleMessage(
      "Your content",
    ),
    "teacherHomeCompletedCount": m624,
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
    "teacherHomeGreetingName": m625,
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
    "teacherHomeSessionCount": m626,
    "teacherHomeSessionEnded": m627,
    "teacherHomeSessionsWord": MessageLookupByLibrary.simpleMessage("sessions"),
    "teacherHomeTakeAttendance": MessageLookupByLibrary.simpleMessage(
      "Take attendance",
    ),
    "teacherHomeTeachingNow": MessageLookupByLibrary.simpleMessage(
      "Teaching now",
    ),
    "teacherHomeTeachingToday": m628,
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
    "teacherInsightDeadline": m629,
    "teacherInsightDismiss": MessageLookupByLibrary.simpleMessage("Dismiss"),
    "teacherInsightDismissed": MessageLookupByLibrary.simpleMessage(
      "Alert dismissed",
    ),
    "teacherInsightEmptyTab": MessageLookupByLibrary.simpleMessage(
      "No data yet",
    ),
    "teacherInsightFinalAverage": m630,
    "teacherInsightGroupHigh": MessageLookupByLibrary.simpleMessage(
      "High level",
    ),
    "teacherInsightGroupMedium": MessageLookupByLibrary.simpleMessage(
      "Medium level",
    ),
    "teacherInsightHasParent": MessageLookupByLibrary.simpleMessage(
      "parent linked",
    ),
    "teacherInsightJoined": m631,
    "teacherInsightLastActive": m632,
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
    "teacherInsightRowMetrics": m633,
    "teacherInsightSession": m634,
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
    "teacherInsightTabAttention": m635,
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
    "teacherLeaveMonthShort": m636,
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
    "teacherLeaveReviewApproveWith": m637,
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
    "teacherLeaveReviewNote": m638,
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
    "teacherLeaveReviewSubstituteShort": m639,
    "teacherLeaveReviewSubstituteTitle": MessageLookupByLibrary.simpleMessage(
      "Substitute",
    ),
    "teacherLeaveReviewUnknownTeacher": MessageLookupByLibrary.simpleMessage(
      "Teacher",
    ),
    "teacherLeaveReviewYou": MessageLookupByLibrary.simpleMessage("You"),
    "teacherLeaveReviewedAt": m640,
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
    "teacherLeaveSubstituteSub": m641,
    "teacherLeaveTabMine": MessageLookupByLibrary.simpleMessage("Mine"),
    "teacherLeaveTabReview": m642,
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
    "teacherLessonMinutes": m643,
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
    "teacherLiveDeviceFailed": m644,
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
    "teacherLiveListTitle": m645,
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
    "teacherLiveRecActive": m646,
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
    "teacherLiveRecDeleteBody": m647,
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
    "teacherLiveRecPart": m648,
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
    "teacherLiveRoomCloseWarning": MessageLookupByLibrary.simpleMessage(
      "Session ended, but some participants may still be connected.",
    ),
    "teacherLiveRoomTitle": MessageLookupByLibrary.simpleMessage("Classroom"),
    "teacherLiveScheduledAt": m649,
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
    "teacherManageAttempts": m650,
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
    "teacherManageDuplicatedToast": m651,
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
    "teacherManageExtPending": m652,
    "teacherManageExtReject": MessageLookupByLibrary.simpleMessage("Reject"),
    "teacherManageExtRejected": MessageLookupByLibrary.simpleMessage(
      "Rejected",
    ),
    "teacherManageExtRejectedToast": MessageLookupByLibrary.simpleMessage(
      "Extension rejected",
    ),
    "teacherManageExtRow": m653,
    "teacherManageExtSent": m654,
    "teacherManageExtSheetTitle": m655,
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
    "teacherManageExtendedToast": m656,
    "teacherManageExtensionActive": m657,
    "teacherManageExtensionCount": MessageLookupByLibrary.simpleMessage(
      "extension requests",
    ),
    "teacherManageExtensionPending": m658,
    "teacherManageFailedTests": MessageLookupByLibrary.simpleMessage(
      "Most failed tests",
    ),
    "teacherManageFinalizeAcceptedOnly": MessageLookupByLibrary.simpleMessage(
      "Only submissions passing every test",
    ),
    "teacherManageFinalizeCount": m659,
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
    "teacherManageFinalizeTitle": m660,
    "teacherManageFinalizedToast": m661,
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
    "teacherManageNotSubmittedSection": m662,
    "teacherManageQualityCompile": m663,
    "teacherManageQualityHotspot": m664,
    "teacherManageQualityLowAccepted": m665,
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
    "teacherManageRegradeFinalized": m666,
    "teacherManageRegradeHint": MessageLookupByLibrary.simpleMessage(
      "Regrade unfinalized submissions with the current test cases",
    ),
    "teacherManageRegradeToast": m667,
    "teacherManageRegrading": MessageLookupByLibrary.simpleMessage(
      "Regrading after test cases changed",
    ),
    "teacherManageRemind": MessageLookupByLibrary.simpleMessage("Remind"),
    "teacherManageRemindAgainAt": m668,
    "teacherManageRemindAll": m669,
    "teacherManageRemindSkipped": m670,
    "teacherManageRemindedOn": m671,
    "teacherManageRemindedToast": m672,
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
    "teacherManageSubmittedOn": m673,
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
    "teacherManageTestFailed": m674,
    "teacherManageTestHidden": MessageLookupByLibrary.simpleMessage("hidden"),
    "teacherManageTestNumber": m675,
    "teacherManageTests": m676,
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
    "teacherManageZeroConfirm": m677,
    "teacherManageZeroHint": MessageLookupByLibrary.simpleMessage(
      "Only after the deadline",
    ),
    "teacherManageZeroMessage": MessageLookupByLibrary.simpleMessage(
      "Students who did not submit get zero. You can undo each one from the list.",
    ),
    "teacherManageZeroToast": m678,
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
    "teacherOutlineDeleteLessonBody": m679,
    "teacherOutlineDeleteLessonTitle": MessageLookupByLibrary.simpleMessage(
      "Delete lesson?",
    ),
    "teacherOutlineDeleteSectionBody": m680,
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
    "teacherOutlineSummary": m681,
    "teacherPage": m682,
    "teacherPageNumber": m683,
    "teacherPageOf": m684,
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
    "teacherPublicCourseSub": m685,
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
    "teacherPublicYears": m686,
    "teacherQuestionAcceptedAnswers": MessageLookupByLibrary.simpleMessage(
      "Accepted answers",
    ),
    "teacherQuestionAddAnswer": MessageLookupByLibrary.simpleMessage(
      "Add answer",
    ),
    "teacherQuestionAnswer": m687,
    "teacherQuestionAnswersRequired": MessageLookupByLibrary.simpleMessage(
      "Fill in all answers",
    ),
    "teacherQuestionAtLeastOneCorrect": MessageLookupByLibrary.simpleMessage(
      "Select at least one correct answer",
    ),
    "teacherQuestionDeleteAnswer": m688,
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
    "teacherQuizExplanation": m689,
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
    "teacherQuizManageDeleteBodyAttempts": m690,
    "teacherQuizManageDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t delete",
    ),
    "teacherQuizManageDeleteHint": MessageLookupByLibrary.simpleMessage(
      "Removes it from lessons, attempts are lost",
    ),
    "teacherQuizManageDeleteTitle": m691,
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
    "teacherQuizQuestionMeta": m692,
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
    "teacherQuizSummary": m693,
    "teacherQuizUnlimited": MessageLookupByLibrary.simpleMessage("unlimited"),
    "teacherRange0To100": MessageLookupByLibrary.simpleMessage(
      "Enter 0 to 100",
    ),
    "teacherRange1To100": MessageLookupByLibrary.simpleMessage(
      "Enter 1 to 100",
    ),
    "teacherReminderBeforeList": m694,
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
    "teacherReminderOffsetDays": m695,
    "teacherReminderOffsetHours": m696,
    "teacherReminderOffsetMinutes": m697,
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
    "teacherResourceQuestionCount": m698,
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
    "teacherReviewRejectionReason": m699,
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
    "teacherRoleConfirmMessage": m700,
    "teacherRoleConfirmNoPrimary": m701,
    "teacherRoleConfirmTitle": m702,
    "teacherRoleForbidden": MessageLookupByLibrary.simpleMessage(
      "Only organization admins can change the primary teacher.",
    ),
    "teacherRoleMakePrimary": MessageLookupByLibrary.simpleMessage(
      "Make primary teacher",
    ),
    "teacherRoleMakePrimaryHint": m703,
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
    "teacherRoleSwitcherRetry": m704,
    "teacherRoomChoose": MessageLookupByLibrary.simpleMessage("Choose room"),
    "teacherRoomInherited": MessageLookupByLibrary.simpleMessage(
      "Use class room",
    ),
    "teacherRoomLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load rooms",
    ),
    "teacherRoomNone": MessageLookupByLibrary.simpleMessage("No room"),
    "teacherRoomUnavailable": MessageLookupByLibrary.simpleMessage(
      "Current room unavailable",
    ),
    "teacherSaveFailed": m705,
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
    "teacherSchedRoomValue": m706,
    "teacherSchedSave": MessageLookupByLibrary.simpleMessage("Save"),
    "teacherSchedSaved": MessageLookupByLibrary.simpleMessage("Schedule saved"),
    "teacherSchedSchedule": MessageLookupByLibrary.simpleMessage("Schedule"),
    "teacherSchedSessionNo": m707,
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
    "teacherScheduleDaySummary": m708,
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
    "teacherScheduleSaveFailed": m709,
    "teacherScheduleSelectedClass": MessageLookupByLibrary.simpleMessage(
      "Selected class",
    ),
    "teacherScheduleSessionCount": m710,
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
    "teacherScoreRange": m711,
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
    "teacherSessionCancelledReason": m712,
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
    "teacherSessionRoom": m713,
    "teacherSessionUpdateFailed": m714,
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
    "teacherStartNowHours": m715,
    "teacherStartNowMinutes": m716,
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
    "teacherStartNowSessionGone": MessageLookupByLibrary.simpleMessage(
      "This session is no longer running. Close this sheet and start a new session.",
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
    "teacherStartNowWindow": m717,
    "teacherStatsAllQuestions": MessageLookupByLibrary.simpleMessage(
      "All questions",
    ),
    "teacherStatsAttempts": MessageLookupByLibrary.simpleMessage("attempts"),
    "teacherStatsAvgMinutes": MessageLookupByLibrary.simpleMessage("min avg"),
    "teacherStatsAvgScore": MessageLookupByLibrary.simpleMessage("avg score"),
    "teacherStatsEmpty": MessageLookupByLibrary.simpleMessage(
      "No statistics yet",
    ),
    "teacherStatsFirstTry": m718,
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
    "teacherStatsQuestionAttempts": m719,
    "teacherStatsQuestionN": m720,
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
    "teacherStatsWrongPct": m721,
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
    "teacherSubmissionAttempt": m722,
    "teacherSubmissionAttemptCount": m723,
    "teacherSubmissionBestScore": m724,
    "teacherSubmissionCode": MessageLookupByLibrary.simpleMessage("Code"),
    "teacherSubmissionCompile": MessageLookupByLibrary.simpleMessage(
      "Compile error",
    ),
    "teacherSubmissionDetail": m725,
    "teacherSubmissionEmpty": MessageLookupByLibrary.simpleMessage(
      "No submissions yet.",
    ),
    "teacherSubmissionGraded": MessageLookupByLibrary.simpleMessage("Graded"),
    "teacherSubmissionGrading": MessageLookupByLibrary.simpleMessage("Grading"),
    "teacherSubmissionHeader": m726,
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
    "teacherSubmissionPerStudent": m727,
    "teacherSubmissionPerStudentOf": m728,
    "teacherSubmissionReadOnlyTitle": MessageLookupByLibrary.simpleMessage(
      "Submission · Read only",
    ),
    "teacherSubmissionRunning": MessageLookupByLibrary.simpleMessage(
      "Running testcases",
    ),
    "teacherSubmissionScoreUnit": MessageLookupByLibrary.simpleMessage(
      "/100 points",
    ),
    "teacherSubmissionSummary": m729,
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
    "teacherTagSelectedCount": m730,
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
    "teacherTestcaseInputOutput": m731,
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
    "teacherTestcaseTitle": m732,
    "teacherThresholdAbsent": MessageLookupByLibrary.simpleMessage(
      "Consecutive absences",
    ),
    "teacherThresholdAbsentValue": m733,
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
    "teacherThresholdInactiveValue": m734,
    "teacherThresholdInherited": MessageLookupByLibrary.simpleMessage(
      "inherited",
    ),
    "teacherThresholdInvalid": m735,
    "teacherThresholdMissed": MessageLookupByLibrary.simpleMessage(
      "Consecutive missed assignments",
    ),
    "teacherThresholdMissedValue": m736,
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
    "teacherThresholdRange": m737,
    "teacherThresholdReset": MessageLookupByLibrary.simpleMessage(
      "Reset to default",
    ),
    "teacherThresholdSave": MessageLookupByLibrary.simpleMessage("Save"),
    "teacherThresholdScoreDrop": MessageLookupByLibrary.simpleMessage(
      "Score drop",
    ),
    "teacherThresholdScoreDropValue": m738,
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
    "teacherTodoAwaitingSub": m739,
    "teacherTodoDraft": MessageLookupByLibrary.simpleMessage(
      "draft, not published",
    ),
    "teacherTodoDue": m740,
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
    "teacherTodoExtReason": m741,
    "teacherTodoExtReject": MessageLookupByLibrary.simpleMessage("Reject"),
    "teacherTodoExtRejected": MessageLookupByLibrary.simpleMessage(
      "Extension rejected",
    ),
    "teacherTodoExtSheetMessage": m742,
    "teacherTodoExtSheetTitle": MessageLookupByLibrary.simpleMessage(
      "Extension request",
    ),
    "teacherTodoExtensionHint": MessageLookupByLibrary.simpleMessage(
      "Students asked for more time",
    ),
    "teacherTodoExtensionTitle": m743,
    "teacherTodoExtensions": MessageLookupByLibrary.simpleMessage(
      "Extension requests",
    ),
    "teacherTodoFinalizeConfirm": MessageLookupByLibrary.simpleMessage(
      "Finalize",
    ),
    "teacherTodoFinalizeDone": m744,
    "teacherTodoFinalizeHint": MessageLookupByLibrary.simpleMessage(
      "Graded, waiting for you to finalize",
    ),
    "teacherTodoFinalizeKept": m745,
    "teacherTodoFinalizeModeAccepted": MessageLookupByLibrary.simpleMessage(
      "Fully passed",
    ),
    "teacherTodoFinalizeModeAuto": MessageLookupByLibrary.simpleMessage(
      "All auto-graded",
    ),
    "teacherTodoFinalizeNone": MessageLookupByLibrary.simpleMessage(
      "Nothing can be finalized in this mode.",
    ),
    "teacherTodoFinalizePreview": m746,
    "teacherTodoFinalizeSkipped": m747,
    "teacherTodoFinalizeTitle": MessageLookupByLibrary.simpleMessage(
      "Finalize grades",
    ),
    "teacherTodoJudgeErrorSub": m748,
    "teacherTodoManualSub": m749,
    "teacherTodoMissingSub": m750,
    "teacherTodoMore": m751,
    "teacherTodoOverdue": MessageLookupByLibrary.simpleMessage(
      "Overdue with missing work",
    ),
    "teacherTodoOverdueHint": MessageLookupByLibrary.simpleMessage(
      "Not submitted, past due",
    ),
    "teacherTodoRegradeDone": m752,
    "teacherTodoRegradeFinalized": m753,
    "teacherTodoRegradeQueued": MessageLookupByLibrary.simpleMessage(
      "Grading will run in a few minutes.",
    ),
    "teacherTodoRemindDone": m754,
    "teacherTodoRemindSkipped": m755,
    "teacherTodoScheduled": m756,
    "teacherTodoScopeMe": MessageLookupByLibrary.simpleMessage("Mine"),
    "teacherTodoScopeOrg": MessageLookupByLibrary.simpleMessage(
      "Whole organization",
    ),
    "teacherTodoStuck": MessageLookupByLibrary.simpleMessage(
      "Stuck or failed grading",
    ),
    "teacherTodoStuckSub": m757,
    "teacherTodoSubmittedSub": m758,
    "teacherTodoSumAwaiting": m759,
    "teacherTodoSumExtensions": m760,
    "teacherTodoSumOverdue": m761,
    "teacherTodoSumStuck": m762,
    "teacherTodoTitle": MessageLookupByLibrary.simpleMessage(
      "Assignment to-do",
    ),
    "teacherTodoUngradedHint": MessageLookupByLibrary.simpleMessage(
      "Submitted, not graded yet",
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
    "teacherVideoProgress": m763,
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
    "teacherVideoStatusUploading": m764,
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
    "teacherWalletCancelConfirm": m765,
    "teacherWalletCancelFailed": m766,
    "teacherWalletCancelRequest": MessageLookupByLibrary.simpleMessage(
      "Cancel request",
    ),
    "teacherWalletCancelShort": MessageLookupByLibrary.simpleMessage("Cancel"),
    "teacherWalletCancelled": MessageLookupByLibrary.simpleMessage(
      "Request cancelled",
    ),
    "teacherWalletCourseLabel": MessageLookupByLibrary.simpleMessage("Course"),
    "teacherWalletDetailAccount": m767,
    "teacherWalletDetailAmount": m768,
    "teacherWalletDetailBank": m769,
    "teacherWalletDetailBuyer": m770,
    "teacherWalletDetailCourse": m771,
    "teacherWalletDetailHolder": m772,
    "teacherWalletDetailOrder": m773,
    "teacherWalletDetailReason": m774,
    "teacherWalletDetailStatus": m775,
    "teacherWalletDetailTime": m776,
    "teacherWalletDetailTitle": MessageLookupByLibrary.simpleMessage("Details"),
    "teacherWalletDetailTransferId": m777,
    "teacherWalletDirIn": MessageLookupByLibrary.simpleMessage("Income"),
    "teacherWalletFeeBackLine": m778,
    "teacherWalletFeeLine": m779,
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
    "teacherWalletOrderOn": m780,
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
    "teacherWalletTabPendingCount": m781,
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
    "teacherWalletWithdrawTo": m782,
    "teacherWalletWithdrawalKind": MessageLookupByLibrary.simpleMessage(
      "Withdrawal",
    ),
    "teacherWeekdayNumber": m783,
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
    "teacherWithdrawConfirm": m784,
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
    "teacherWorkplaceSwitchFailed": m785,
    "teacherWorkplaceTitle": MessageLookupByLibrary.simpleMessage("Workplace"),
    "teacherWorkplaceWithLabel": m786,
    "termsOfService": MessageLookupByLibrary.simpleMessage("Terms of Service"),
    "themeVariantAutumn": MessageLookupByLibrary.simpleMessage("Autumn"),
    "themeVariantAutumnHint": MessageLookupByLibrary.simpleMessage(
      "Falling leaves",
    ),
    "themeVariantClassic": MessageLookupByLibrary.simpleMessage("Classic"),
    "themeVariantClassicHint": MessageLookupByLibrary.simpleMessage("Default"),
    "themeVariantSpring": MessageLookupByLibrary.simpleMessage("Spring"),
    "themeVariantSpringHint": MessageLookupByLibrary.simpleMessage(
      "Peach and apricot blossoms",
    ),
    "themeVariantSummer": MessageLookupByLibrary.simpleMessage("Summer"),
    "themeVariantSummerHint": MessageLookupByLibrary.simpleMessage(
      "Sunshine and sea",
    ),
    "themeVariantWinter": MessageLookupByLibrary.simpleMessage("Winter"),
    "themeVariantWinterHint": MessageLookupByLibrary.simpleMessage(
      "Snow and icy blue",
    ),
    "thisDevice": MessageLookupByLibrary.simpleMessage("This device"),
    "thisMonth": MessageLookupByLibrary.simpleMessage("this month"),
    "toggleVisibility": MessageLookupByLibrary.simpleMessage(
      "Toggle section visibility",
    ),
    "totalEarnings": MessageLookupByLibrary.simpleMessage("Total Earnings"),
    "tryAgainButton": MessageLookupByLibrary.simpleMessage("Try Again"),
    "unknownDevice": MessageLookupByLibrary.simpleMessage("Unknown device"),
    "unlink": MessageLookupByLibrary.simpleMessage("Unlink"),
    "unlinkAccount": m787,
    "unlinkAccountContent": m788,
    "unlinkedAccount": m789,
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
    "version": m790,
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
    "websiteHint": MessageLookupByLibrary.simpleMessage("E.g: yourname.design"),
    "websiteLabel": MessageLookupByLibrary.simpleMessage("Website"),
    "whereYouLoggedIn": MessageLookupByLibrary.simpleMessage(
      "Where you\'re logged in",
    ),
    "xpPoints": MessageLookupByLibrary.simpleMessage("XP Points"),
    "yearsExperience": MessageLookupByLibrary.simpleMessage("Years experience"),
    "yourAccount": MessageLookupByLibrary.simpleMessage("Your account"),
    "yourCertificates": MessageLookupByLibrary.simpleMessage(
      "Your Certificates",
    ),
  };
}
