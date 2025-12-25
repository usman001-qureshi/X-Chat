import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../controller/providers/chat_provider.dart';
import '../../../controller/providers/user_provider.dart';
import '../../../controller/services/chat_services.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_images.dart';
import '../../constants/paddings_and_margins.dart';
import '../../widgets/image_box.dart';
import 'message_screen.dart';

class ChatScreen extends HookConsumerWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatsData = ref.watch(chatsStreamProvider);
    final usersData = ref.watch(allUsersListProvider);

    useEffect(() {
      // ref.refresh(authVmProvider).checkAndSetTheme(Supabase.instance.client.auth.currentUser!.id);
      ref.refresh(chatsStreamProvider);
      return null;
    }, []);
    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        leading: const Text(""),
        leadingWidth: 0,
        title: Text(
          "Chat",
          style: GoogleFonts.poppins(
            color: AppColors.offWhite,
            fontWeight: FontWeight.w600,
            fontSize: 22,
          ),
        ),
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarBrightness: Brightness.dark,
          statusBarColor: AppColors.textFiledBg,
        ),
        backgroundColor: AppColors.textFiledBg,
      ),
      body: SafeArea(
        child: Container(
          height: double.infinity,
          width: double.infinity,
          child: RefreshIndicator(
            onRefresh: () async {
              ref.refresh(chatsStreamProvider);
              await Future.delayed(Duration(milliseconds: 300));
            },
            child: ListView(
              padding: AppPaddings.mainBodyPadding,
              // mainAxisAlignment: MainAxisAlignment.start,
              // crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 15),
                Text(
                  "Custom Chats:",
                  style: GoogleFonts.poppins(
                    color: AppColors.offWhite,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                chatsData.when(
                  data: (chats) {
                    return chats.isNotEmpty
                        ? ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: chats.length,
                            padding: EdgeInsets.zero,
                            scrollDirection: Axis.vertical,
                            itemBuilder: (context, index) {
                              final senderName = chats[index].senderName;
                              final rawLast = chats[index].lastMsg ?? '';
                              final display = rawLast.isEmpty
                                  ? "👋 Say hello and start a conversation!"
                                  : "$senderName: $rawLast";

                              final normalStyle = GoogleFonts.poppins(
                                color: AppColors.blackText,
                                fontWeight: FontWeight.w500,
                                fontSize: 13.0,
                              );
                              final linkStyle = GoogleFonts.poppins(
                                color: AppColors.blue,
                                fontWeight: FontWeight.w600,
                                fontSize: 13.0,
                              );

                              Widget lastMessageWidget = Text.rich(
                                parseMarkdownLinksToTextSpan(
                                  text: display,
                                  normalStyle: normalStyle,
                                  linkStyle: linkStyle,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              );
                              int count = 0;
                              if (chats[index].type == "custom group") {
                                final myUserId = Supabase
                                    .instance
                                    .client
                                    .auth
                                    .currentUser!
                                    .id;
                                if (kDebugMode) {
                                  print(
                                    "counts ${chats[index].unreadCounts?[myUserId]}",
                                  );
                                }
                                count =
                                    chats[index].unreadCounts?[myUserId] ?? 0;
                              } else {
                                count = chats[index].unreadCount;
                              }
                              return InkWell(
                                splashColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () async {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => MessageScreen(
                                        receiverId: chats[index].userId,
                                        receiverImage: chats[index].image,
                                        receiverName: chats[index].name,
                                      ),
                                    ),
                                  );
                                  await ref
                                      .read(chatServiceProvider)
                                      .markAsRead(chats[index].userId);
                                },
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              InkWell(
                                                onTap: () {},
                                                child: Container(
                                                  height: 45,
                                                  width: 45,
                                                  decoration: BoxDecoration(
                                                    color:
                                                        AppColors.darkChocolate,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          5,
                                                        ),
                                                  ),
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          5,
                                                        ),
                                                    child:
                                                        chats[index]
                                                            .image
                                                            .isNotEmpty
                                                        ? ImageBox(
                                                            boxFit:
                                                                BoxFit.cover,
                                                            imageUrl:
                                                                chats[index]
                                                                    .image,
                                                            height: 51,
                                                            width: 51,
                                                          )
                                                        : chats[index].type ==
                                                              "1-1"
                                                        ? Icon(
                                                            Icons.person,
                                                            color: AppColors
                                                                .offWhite,
                                                            size: 30,
                                                          )
                                                        : SvgPicture.asset(
                                                            AppImages.groupIcon,
                                                            color: AppColors
                                                                .offWhite,
                                                          ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      chats[index].name,
                                                      style:
                                                          GoogleFonts.poppins(
                                                            color: AppColors
                                                                .offWhite,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            fontSize: 15,
                                                          ),
                                                    ),
                                                    chats[index].type !=
                                                            "custom group"
                                                        ? Text(
                                                            chats[index].type ==
                                                                        "custom group" &&
                                                                    chats[index]
                                                                            .lastMsg ==
                                                                        ""
                                                                ? "👋 Say hello and start a conversation!"
                                                                : "${chats[index].senderId == Supabase.instance.client.auth.currentUser!.id ? "You: " : "${chats[index].senderName}: "}${chats[index].lastMsg}",
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            maxLines: 1,
                                                            style: GoogleFonts.poppins(
                                                              color: AppColors
                                                                  .blackText,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              fontSize: 13,
                                                            ),
                                                          )
                                                        : lastMessageWidget,
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              chats[index].time == 0
                                                  ? ""
                                                  : timeago.format(
                                                      DateTime.fromMillisecondsSinceEpoch(
                                                        chats[index].time,
                                                      ),
                                                    ),
                                              style: GoogleFonts.poppins(
                                                color: AppColors.lightGreyText,
                                                fontWeight: FontWeight.w500,
                                                fontSize: 12,
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Visibility(
                                              visible:
                                                  count > 0 &&
                                                  chats[index].senderId !=
                                                      Supabase
                                                          .instance
                                                          .client
                                                          .auth
                                                          .currentUser!
                                                          .id,
                                              child: CircleAvatar(
                                                radius: 9,
                                                backgroundColor:
                                                    AppColors.lightPurple,
                                                child: Center(
                                                  child: Text(
                                                    count.toString(),
                                                    style: GoogleFonts.poppins(
                                                      color: AppColors.offWhite,
                                                      fontSize: 9,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Container(
                                      height: 1,
                                      color: AppColors.deviderColor,
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                ),
                              );
                            },
                          )
                        : Center(
                            child: Text(
                              "No one to one chats found!",
                              style: GoogleFonts.poppins(
                                color: AppColors.offWhite,
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          );
                  },
                  error: (error, stacktrace) {
                    ref.refresh(chatsStreamProvider);
                    return Center(
                      child: Text(
                        "Loading....",
                        style: GoogleFonts.poppins(
                          color: AppColors.offWhite,
                          fontWeight: FontWeight.w400,
                          fontSize: 12,
                        ),
                      ),
                    );
                  },
                  loading: () {
                    return Center(
                      child: LoadingAnimationWidget.progressiveDots(
                        color: AppColors.offWhite,
                        size: 30,
                      ),
                    );
                  },
                ),
                SizedBox(height: 20),
                usersData.when(
                  data: (users) {
                    return users.isNotEmpty
                        ? ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: users.length,
                            padding: EdgeInsets.zero,
                            scrollDirection: Axis.vertical,
                            itemBuilder: (context, index) {
                              final senderName = users[index].name;

                              final display =
                                  "👋 Say hello and start a conversation!";

                              final normalStyle = GoogleFonts.poppins(
                                color: AppColors.blackText,
                                fontWeight: FontWeight.w500,
                                fontSize: 13.0,
                              );
                              final linkStyle = GoogleFonts.poppins(
                                color: AppColors.blue,
                                fontWeight: FontWeight.w600,
                                fontSize: 13.0,
                              );

                              Widget lastMessageWidget = Text.rich(
                                parseMarkdownLinksToTextSpan(
                                  text: display,
                                  normalStyle: normalStyle,
                                  linkStyle: linkStyle,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              );
                              int count = 0;

                              return InkWell(
                                splashColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () async {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => MessageScreen(
                                        receiverId: users[index].userId,
                                        receiverImage: users[index].image,
                                        receiverName: users[index].name,
                                      ),
                                    ),
                                  );
                                  await ref
                                      .read(chatServiceProvider)
                                      .markAsRead(users[index].userId);
                                },
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              InkWell(
                                                onTap: () {},
                                                child: Container(
                                                  height: 45,
                                                  width: 45,
                                                  decoration: BoxDecoration(
                                                    color:
                                                        AppColors.darkChocolate,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          5,
                                                        ),
                                                  ),
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          5,
                                                        ),
                                                    child:
                                                        users[index]
                                                            .image
                                                            .isNotEmpty
                                                        ? ImageBox(
                                                            boxFit:
                                                                BoxFit.cover,
                                                            imageUrl:
                                                                users[index]
                                                                    .image,
                                                            height: 51,
                                                            width: 51,
                                                          )
                                                        : Icon(
                                                            Icons.person,
                                                            color: AppColors
                                                                .offWhite,
                                                            size: 30,
                                                          ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      users[index].name,
                                                      style:
                                                          GoogleFonts.poppins(
                                                            color: AppColors
                                                                .offWhite,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            fontSize: 15,
                                                          ),
                                                    ),
                                                    Text(
                                                      "👋 Say hello and start a conversation!",
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      maxLines: 1,
                                                      style:
                                                          GoogleFonts.poppins(
                                                            color: AppColors
                                                                .blackText,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            fontSize: 13,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Container(
                                      height: 1,
                                      color: AppColors.deviderColor,
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                ),
                              );
                            },
                          )
                        : Center(
                            child: Text(
                              "No one to one chats found!",
                              style: GoogleFonts.poppins(
                                color: AppColors.offWhite,
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          );
                  },
                  error: (error, stacktrace) {
                    ref.refresh(chatsStreamProvider);
                    return Center(
                      child: Text(
                        "Loading....",
                        style: GoogleFonts.poppins(
                          color: AppColors.offWhite,
                          fontWeight: FontWeight.w400,
                          fontSize: 12,
                        ),
                      ),
                    );
                  },
                  loading: () {
                    return Center(
                      child: LoadingAnimationWidget.progressiveDots(
                        color: AppColors.offWhite,
                        size: 30,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

TextSpan parseMarkdownLinksToTextSpan({
  required String text,
  required TextStyle normalStyle,
  required TextStyle linkStyle,
  // required void Function(String linkText, String href) onTapLink,
}) {
  final pattern = RegExp(r'\[([^\]]+)\]\(([^)]+)\)'); // matches [text](href)
  final matches = pattern.allMatches(text);

  int lastEnd = 0;
  final children = <TextSpan>[];

  for (final m in matches) {
    // add plain text before the match
    if (m.start > lastEnd) {
      children.add(
        TextSpan(text: text.substring(lastEnd, m.start), style: normalStyle),
      );
    }

    final linkText = m.group(1) ?? '';
    final href = m.group(2) ?? '';

    final recognizer = TapGestureRecognizer()
      ..onTap = () {
        // onTapLink(linkText, href);
      };

    children.add(
      TextSpan(text: linkText, style: linkStyle, recognizer: recognizer),
    );

    lastEnd = m.end;
  }

  // trailing plain text
  if (lastEnd < text.length) {
    children.add(TextSpan(text: text.substring(lastEnd), style: normalStyle));
  }

  return TextSpan(children: children, style: normalStyle);
}
